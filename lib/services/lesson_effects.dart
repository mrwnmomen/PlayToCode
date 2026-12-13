import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

enum Cue { pop, tap, correct, retry, streak, complete, perfect }

class LessonEffects {
  static final _pools = <Cue, Future<AudioPool>>{};
  static bool audioEnabled = false;
  static bool Function() soundOn = () => true;
  static int _cueSerial = 0;

  static void buttonPop() {
    if (!audioEnabled || !soundOn()) return;
    final serial = ++_cueSerial;
    // Let a more specific cue from the button action take precedence.
    scheduleMicrotask(() {
      if (serial == _cueSerial && soundOn()) unawaited(_play(Cue.pop));
    });
  }

  static Future<void> _play(Cue cue) async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await const MethodChannel('playtocode/systemSounds')
            .invokeMethod<void>('play', cue.name);
        return;
      }
      final pool = await _pools.putIfAbsent(
          cue,
          () => AudioPool.create(
                source: AssetSource('sounds/${cue.name}.wav'),
                maxPlayers: 2,
                audioContext: AudioContext(
                  iOS:
                      AudioContextIOS(category: AVAudioSessionCategory.ambient),
                  android: const AudioContextAndroid(
                      audioFocus: AndroidAudioFocus.none),
                ),
              ));
      // Cue levels are mastered in the WAVs for consistent system playback.
      await pool.start();
    } catch (error) {
      _pools.remove(cue);
      debugPrint('Audio unavailable for ${cue.name}: $error');
    }
  }

  static void play(Cue cue, {required bool sound}) {
    _cueSerial++;
    if (sound && audioEnabled) unawaited(_play(cue));
    unawaited(_haptic(cue));
  }

  static Future<void> _haptic(Cue cue) async {
    try {
      await switch (cue) {
        Cue.pop || Cue.tap => HapticFeedback.selectionClick(),
        Cue.correct => HapticFeedback.successNotification(),
        Cue.retry => HapticFeedback.warningNotification(),
        Cue.streak || Cue.perfect => HapticFeedback.heavyImpact(),
        Cue.complete => HapticFeedback.successNotification(),
      };
    } on PlatformException catch (_) {
      // Feedback is optional on devices without a vibration motor.
    } on MissingPluginException catch (_) {}
  }
}
