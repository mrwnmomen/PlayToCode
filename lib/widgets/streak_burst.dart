import 'medals.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/lesson_effects.dart';

import 'package:shared_preferences/shared_preferences.dart';
import '../services/app_state.dart';

// Account celebrations are separate from local and Lab progress.
final _fallbackDays = <String, String>{};

Future<bool> claimCelebration(String scope, DateTime now) async {
  final key = 'playToCode.celebration.$scope';
  final day = now.toIso8601String().substring(0, 10);
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(key) == day || _fallbackDays[key] == day) return false;
    _fallbackDays[key] = day;
    try {
      await prefs.setString(key, day);
    } catch (_) {/* Keep the in-memory marker. */}
  } catch (_) {
    if (_fallbackDays[key] == day) return false;
    _fallbackDays[key] = day;
  }
  return true;
}

Future<void> localLessonFeedback(
    BuildContext context, AppState state, LessonResult result) async {
  final streak = state.streak;
  final celebrate =
      !result.review && streak > 0 && state.claimLessonCelebration();
  if (!context.mounted) return;
  playMedals(context, [
    if (result.xpEarned > 0)
      for (final m in medals(state.lessons.length))
        if (m.goal == state.completedLessonIds.length) m,
    if (celebrate && streak == 3) streakMedal,
    if (state.claimGoalCelebration()) dailyMedal,
    if (result.accuracy == 1) perfectMedal,
  ]);
  if (celebrate) {
    celebrateStreak(context, streak - 1, streak, sound: state.sound);
  } else {
    LessonEffects.play(result.accuracy == 1 ? Cue.perfect : Cue.complete,
        sound: state.sound);
  }
}

/// Returns true when the streak cue replaces the ordinary answer cue.
bool celebrateStreak(BuildContext context, int before, int after,
    {required bool sound}) {
  if (after <= before || after <= 0) return false;
  LessonEffects.play(Cue.streak, sound: sound);
  final overlay = Overlay.of(context, rootOverlay: true);
  final still = MediaQuery.disableAnimationsOf(context);
  late final OverlayEntry entry;
  entry = OverlayEntry(
      builder: (_) => Positioned.fill(
          child: IgnorePointer(
              child: SafeArea(
                  child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 1850),
                              onEnd: () {
                                if (_active == entry) _remove();
                              },
                              builder: (_, t, child) {
                                final enter = Curves.easeOutBack
                                    .transform((t * 5).clamp(0, 1));
                                final exit = ((t - .82) / .18).clamp(0.0, 1.0);
                                final pop = still ? 1.0 : enter;
                                return Opacity(
                                    opacity: still
                                        ? 1
                                        : math.min(1.0, t * 10) * (1 - exit),
                                    child: Transform.translate(
                                        offset: Offset(
                                            0,
                                            still
                                                ? 0
                                                : (pop - 1) * 62 - exit * 30),
                                        child: _StreakBadge(before, after,
                                            still ? .7 : t, pop)));
                              })))))));
  _remove();
  _owner = overlay;
  _active = entry;
  overlay.insert(entry);
  return true;
}

OverlayState? _owner;
OverlayEntry? _active;
void _remove() {
  final old = _active;
  _active = null;
  final owner = _owner;
  _owner = null;
  if (old != null && owner?.mounted == true) {
    old.remove();
    old.dispose();
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge(this.before, this.after, this.t, this.pop);
  final int before, after;
  final double t, pop;
  @override
  Widget build(BuildContext context) {
    final roll = Curves.easeOutCubic.transform(((t - .08) * 5).clamp(0, 1));
    final spark = Curves.easeOut.transform(((t - .07) * 2.3).clamp(0, 1));
    const gold = Color(0xffffd449);
    return Semantics(
        liveRegion: true,
        label: '$after day streak',
        excludeSemantics: true,
        child: Material(
            key: const ValueKey('streak-burst'),
            color: const Color(0xff242442),
            elevation: 10,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
                side: const BorderSide(color: gold, width: 2)),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 24, 6),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox.square(
                      dimension: 76,
                      child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            for (var i = 0; i < 10; i++)
                              Transform.translate(
                                  offset: Offset.fromDirection(
                                      i * math.pi / 5, 17 + spark * 35),
                                  child: Opacity(
                                      opacity: 1 - spark,
                                      child: Icon(Icons.auto_awesome_rounded,
                                          size: i.isEven ? 16 : 9,
                                          color: i.isEven
                                              ? gold
                                              : Colors.deepOrangeAccent))),
                            Transform.scale(
                                scale:
                                    pop * (1 + .16 * math.sin(roll * math.pi)),
                                child: SvgPicture.asset('assets/art/Streak.svg',
                                    width: 54, height: 54)),
                          ])),
                  Flexible(
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(children: [
                            SizedBox(
                                height: 45,
                                child: ClipRect(
                                    child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                      for (final item in [
                                        (before, -roll),
                                        (after, 1 - roll)
                                      ])
                                        Transform.translate(
                                            offset: Offset(0, 46 * item.$2),
                                            child: Text('${item.$1}',
                                                style: const TextStyle(
                                                    fontFamily: 'Lilita',
                                                    fontSize: 38,
                                                    color: gold,
                                                    height: 1))),
                                    ]))),
                            const Text(' day streak!',
                                style: TextStyle(
                                    fontFamily: 'Lilita',
                                    fontSize: 24,
                                    color: Colors.white))
                          ])))
                ]))));
  }
}
