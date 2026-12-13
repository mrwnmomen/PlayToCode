import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class CloudService extends ChangeNotifier {
  static const emulator =
      bool.fromEnvironment('USE_FIREBASE_EMULATORS', defaultValue: true);
  static const host =
      String.fromEnvironment('EMULATOR_HOST', defaultValue: '127.0.0.1');
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID',
      defaultValue: 'demo-playtocode');
  static const baseUrl = String.fromEnvironment('API_URL');
  Map<String, dynamic>? profile;
  String? initializationError;
  FirebaseAuth get auth => FirebaseAuth.instance;
  String? get accountId => auth.currentUser?.uid;
  String get accountEmail => auth.currentUser?.email ?? '';
  bool get emailVerified => auth.currentUser?.emailVerified ?? false;
  Future<void> resetPassword([String? email]) =>
      auth.sendPasswordResetEmail(email: (email ?? accountEmail).trim());
  String? verificationNotice;
  int _retryAt = 0;
  int get verificationWait =>
      ((_retryAt - DateTime.now().millisecondsSinceEpoch) / 1000)
          .ceil()
          .clamp(0, 300);
  Future<void> _restoreCooldown() async {
    verificationNotice = null;
    _retryAt = 0;
    if (accountId == null || emailVerified) return;
    final prefs = await SharedPreferences.getInstance();
    _retryAt = prefs.getInt('verify.$accountId') ?? 0;
    if (verificationWait > 0)
      verificationNotice =
          'Check your inbox and spam folder before requesting another link.';
  }

  Future<void> refreshVerification() async {
    final user = auth.currentUser;
    if (user == null) throw Exception('Sign in to verify your email.');
    await user.reload();
    if (emailVerified) await auth.currentUser!.getIdToken(true);
  }

  Future<void> requestEmailVerification() async {
    await refreshVerification();
    if (emailVerified || verificationWait > 0) return;
    final user = auth.currentUser!;
    final prefs = await SharedPreferences.getInstance();
    Future<void> wait(int seconds) async {
      _retryAt = DateTime.now().millisecondsSinceEpoch + seconds * 1000;
      await prefs.setInt('verify.${user.uid}', _retryAt);
    }

    try {
      await user.sendEmailVerification();
      verificationNotice =
          'Link sent to ${user.email}. Open it, then return here to confirm.';
      await wait(90);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'too-many-requests') {
        await wait(300);
        verificationNotice =
            'Firebase paused email requests. Check for a previous link. You can still check your status below.';
        throw Exception(verificationNotice);
      }
      rethrow;
    }
  }

  String get apiBase => baseUrl.isNotEmpty
      ? baseUrl
      : emulator
          ? 'http://$host:5001/$projectId/us-central1/api'
          : 'https://us-central1-$projectId.cloudfunctions.net/api';
  Future<void> initialize() async {
    initializationError = null;
    try {
      if (!emulator &&
          (projectId.startsWith('demo-') ||
              const String.fromEnvironment('FIREBASE_API_KEY').isEmpty ||
              const String.fromEnvironment('FIREBASE_APP_ID').isEmpty ||
              const String.fromEnvironment('FIREBASE_SENDER_ID').isEmpty)) {
        throw Exception(
            'Production Firebase settings are missing. Configure this build before connecting.');
      }
      if (emulator && !kIsWeb) {
        // Firebase Installations validates key format even with local Auth.
        // This non-secret placeholder is used only with the emulator.
        await Firebase.initializeApp(
            options: FirebaseOptions(
          apiKey: 'AIzaSyAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA',
          appId: defaultTargetPlatform == TargetPlatform.iOS ||
                  defaultTargetPlatform == TargetPlatform.macOS
              ? '1:123456789:ios:0123456789abcdef'
              : '1:123456789:android:0123456789abcdef',
          messagingSenderId: '123456789',
          projectId: projectId,
        ));
      } else {
        await Firebase.initializeApp(
            options: const FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_API_KEY',
              defaultValue: 'demo-key'),
          appId: String.fromEnvironment('FIREBASE_APP_ID',
              defaultValue: '1:123456789:web:playtocode'),
          messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID',
              defaultValue: '123456789'),
          projectId: projectId,
          authDomain: '$projectId.firebaseapp.com',
          iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID'),
        ));
      }
      if (emulator) await auth.useAuthEmulator(host, 9099);
      if (auth.currentUser != null) {
        await _restoreCooldown();
        try {
          profile = await call('/me') as Map<String, dynamic>;
        } catch (_) {
          profile = await call('/account',
                  method: 'POST',
                  data: {'name': auth.currentUser!.displayName ?? 'Learner'})
              as Map<String, dynamic>;
        }
      }
    } catch (e) {
      initializationError = explain(e);
    }
    notifyListeners();
  }

  Future<dynamic> call(String path,
      {String method = 'GET', Map<String, dynamic>? data}) async {
    final token = await auth.currentUser?.getIdToken();
    if (token == null) throw Exception('Please sign in.');
    final request = http.Request(method, Uri.parse('$apiBase$path'));
    request.headers.addAll(
        {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'});
    if (data != null) request.body = jsonEncode(data);
    final streamed = await request.send().timeout(const Duration(seconds: 25));
    final response = await http.Response.fromStream(streamed);
    final decoded = jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw Exception(decoded['error'] ?? 'Request failed');
    }
    return decoded;
  }

  Future<void> signIn(String email, String password) async {
    await auth.signInWithEmailAndPassword(
        email: email.trim(), password: password);
    await _restoreCooldown();
    profile = await call('/account',
            method: 'POST',
            data: {'name': auth.currentUser!.displayName ?? 'Learner'})
        as Map<String, dynamic>;
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    await auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    await auth.currentUser!.updateDisplayName(name.trim());
    profile =
        await call('/account', method: 'POST', data: {'name': name.trim()})
            as Map<String, dynamic>;
    await _restoreCooldown();
    if (!emulator) {
      try {
        await requestEmailVerification();
      } catch (e) {
        verificationNotice = explain(e);
      }
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    profile = await call('/me') as Map<String, dynamic>;
    notifyListeners();
  }

  Future<void> update(Map<String, dynamic> patch) async {
    profile =
        await call('/me', method: 'PUT', data: patch) as Map<String, dynamic>;
    notifyListeners();
  }

  Future<void> buy(String item) async {
    profile = await call('/store/buy', method: 'POST', data: {'item': item})
        as Map<String, dynamic>;
    notifyListeners();
  }

  Future<void> signOut() async {
    await auth.signOut();
    profile = null;
    notifyListeners();
  }

  static String explain(Object e) {
    if (e is FirebaseAuthException) {
      return switch (e.code) {
        'invalid-credential' => 'Email or password is incorrect.',
        'email-already-in-use' => 'This email already has an account.',
        'weak-password' =>
          'Use a stronger password with at least 8 characters.',
        'network-request-failed' =>
          'Unable to connect. Check your internet connection.',
        'requires-recent-login' ||
        'user-token-expired' =>
          'Sign out and sign back in to refresh your session.',
        'quota-exceeded' =>
          'The email quota is exhausted. Check for a previous link or contact support.',
        'too-many-requests' => 'Too many attempts. Please wait and try again.',
        _ => e.message ?? 'Authentication failed.'
      };
    }
    return e.toString().replaceFirst('Exception: ', '');
  }
}
