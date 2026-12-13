import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_state.dart';
import 'cloud_service.dart';

/// One private Classic save per Firebase user. The Lab never attaches to it.
class ClassicSync extends ChangeNotifier {
  ClassicSync(this.cloud, this.state, this.prefs) : uid = cloud.accountId!;
  final CloudService cloud;
  final AppState state;
  final SharedPreferences prefs;
  final String uid;
  String get key => 'classic.pending.$uid';
  int revision = 0;
  String? _pending;
  String? _last;
  String? error;
  bool conflict = false;
  bool get dirty => _pending != null;
  Timer? _timer;
  Future<void>? _sending;
  bool _closed = false;
  Future<void> _writes = Future.value();

  Future<void> open() async {
    final pending = prefs.getString(key);
    final remote = await cloud.call('/saves/classic') as Map;
    revision = remote['revision'] as int;
    final saved = remote['snapshot'] as String?;
    if (pending != null) {
      final local = jsonDecode(pending) as Map;
      if (local['snapshot'] != saved) {
        _pending = local['snapshot'] as String;
        conflict = local['revision'] != revision;
        revision = local['revision'] as int;
      } else {
        await prefs.remove(key);
      }
    }
    final raw = _pending ?? saved;
    if (raw != null) {
      if (!state.importBackup(raw))
        throw const FormatException('Could not restore Classic progress.');
    } else {
      final profile = cloud.profile!;
      state.finishOnboarding(
          profile['name'] as String, profile['dailyGoal'] as int);
      state.setSound(profile['sound'] != false);
    }
    _last = state.exportBackup();
    state.addListener(_changed);
    if (dirty && !conflict) unawaited(flush());
  }

  void _record() {
    final raw = _pending;
    final version = revision;
    _writes = _writes.then((_) async {
      final ok = raw == null
          ? await prefs.remove(key)
          : await prefs.setString(
              key, jsonEncode({'revision': version, 'snapshot': raw}));
      if (!ok) throw StateError('Storage unavailable');
    }).catchError((Object _) {
      if (!_closed) {
        error = 'Device save failed. Sync before closing.';
        notifyListeners();
      }
    });
  }

  void _changed() {
    final raw = state.exportBackup();
    if (raw == _last) return;
    _pending = _last = raw;
    _record();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 850), flush);
    notifyListeners();
  }

  Future<void> flush() {
    _timer?.cancel();
    return _sending ??= _send().whenComplete(() {
      _sending = null;
    });
  }

  Future<void> _send() async {
    while (!_closed && dirty && !conflict) {
      final raw = _pending!;
      try {
        if (cloud.accountId != uid) throw StateError('Account changed');
        final result = await cloud.call('/saves/classic',
            method: 'PUT', data: {'snapshot': raw, 'revision': revision});
        revision = result['revision'] as int;
        if (_pending == raw) _pending = null;
        error = null;
        _record();
        await _writes;
      } catch (e) {
        conflict = e.toString().contains('Progress changed on another device');
        error = 'Could not sync. Check your connection and retry.';
        if (!_closed) notifyListeners();
        return;
      }
      if (!_closed) notifyListeners();
    }
  }

  Future<void> resolve({required bool useCloud}) async {
    final remote = await cloud.call('/saves/classic') as Map;
    if (_closed) return;
    if (useCloud) {
      state.removeListener(_changed);
      try {
        if (!state.importBackup(remote['snapshot'] as String))
          throw const FormatException('Invalid save');
        _last = state.exportBackup();
        _pending = null;
      } finally {
        state.addListener(_changed);
      }
    }
    revision = remote['revision'] as int;
    conflict = false;
    error = null;
    _record();
    await _writes;
    await flush();
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    state.removeListener(_changed);
    super.dispose();
  }
}
