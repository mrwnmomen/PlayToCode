# Android release configuration

The main manifest now grants Internet access for the connected app. Release builds no longer silently use the debug signing key. Debug builds do not require a production keystore.

Before distributing:

1. Choose a permanent application ID and update applicationId, namespace and the MainActivity Kotlin package/path consistently. Register that application ID in your real Firebase project. The current com.example.playtocode ID is still a development placeholder.
2. Create and securely back up your own upload keystore using Android Studio's signing workflow. Do not send the keystore or passwords in chat.
3. Create `android/key.properties` containing `storeFile`, `storePassword`, `keyAlias` and `keyPassword`. Use an absolute keystore path. This file and keystores are ignored by Git.
4. Configure the registered Android Firebase public app settings in a separate Dart-definition JSON file. Set USE_FIREBASE_EMULATORS=false and the real project ID, API key, Android app ID, sender ID and API URL. Do not reuse the web app ID for Android.
5. Build with `flutter build appbundle --release --dart-define-from-file=/path/to/android-defines.json`.
6. Test the signed build against the deployed backend before distribution. No signed Android build has been produced or verified here; disk space and the remaining local Android SDK setup must be resolved first.

The official release instructions are https://docs.flutter.dev/deployment/android and Android's key-management guidance is https://developer.android.com/studio/publish/app-signing.

Debug builds allow HTTP only to localhost, 127.0.0.1 and Android emulator host 10.0.2.2 through a debug-only network configuration. Release builds do not include this exception.
