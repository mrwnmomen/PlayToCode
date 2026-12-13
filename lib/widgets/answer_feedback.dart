import 'dart:math' as math;
import 'package:flutter/material.dart';

class LessonProgress extends StatelessWidget {
  const LessonProgress(this.value, {super.key});
  final double value;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0, 1)),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      builder: (_, progress, child) => LinearProgressIndicator(
            value: progress,
            minHeight: 14,
            borderRadius: BorderRadius.circular(12),
            color: const Color(0xff49bf72),
            backgroundColor: const Color(0xffe6e1d9),
          ));
}

class AnswerFeedback extends StatelessWidget {
  const AnswerFeedback(
      {super.key,
      required this.correct,
      required this.explanation,
      required this.button,
      this.solution,
      this.reward,
      this.combo = 0});
  final bool correct;
  final String explanation;
  final String? solution, reward;
  final Widget button;
  final int combo;
  @override
  Widget build(BuildContext context) {
    final tone = correct ? const Color(0xff11653f) : const Color(0xffa62840);
    final bg = correct ? const Color(0xffd9f8dc) : const Color(0xffffe2e5);
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: still ? Duration.zero : const Duration(milliseconds: 390),
        child: Material(
            color: bg,
            shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
            child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConstrainedBox(
                          constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.sizeOf(context).height * .31),
                          child: SingleChildScrollView(
                              primary: false,
                              child: Semantics(
                                  liveRegion: true,
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(children: [
                                          Icon(
                                              correct
                                                  ? Icons.check_circle_rounded
                                                  : Icons.cancel_rounded,
                                              color: tone,
                                              size: 38),
                                          const SizedBox(width: 10),
                                          Expanded(
                                              child: Text(
                                                  correct
                                                      ? (combo >= 2
                                                          ? '$combo in a row!'
                                                          : 'SPARK SECURED')
                                                      : 'Not quite',
                                                  style: TextStyle(
                                                      fontFamily: 'Lilita',
                                                      fontSize: 23,
                                                      color: tone))),
                                        ]),
                                        if (solution != null) ...[
                                          const SizedBox(height: 8),
                                          Text('Correct answer: $solution',
                                              style: TextStyle(
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.w800,
                                                  color: tone))
                                        ],
                                        const SizedBox(height: 8),
                                        Text(explanation,
                                            style: const TextStyle(
                                                color: Color(0xff242442),
                                                fontSize: 16,
                                                height: 1.35)),
                                        if (reward != null) ...[
                                          const SizedBox(height: 10),
                                          Text(reward!,
                                              style: TextStyle(
                                                  color: tone,
                                                  fontWeight: FontWeight.w800))
                                        ],
                                      ])))),
                      const SizedBox(height: 14),
                      DecoratedBox(
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(17),
                              boxShadow: [
                                BoxShadow(
                                    color: tone, offset: const Offset(0, 4))
                              ]),
                          child: FilledButtonTheme(
                              data: FilledButtonThemeData(
                                  style: FilledButton.styleFrom(
                                      backgroundColor: correct
                                          ? const Color(0xff178153)
                                          : const Color(0xffc13450),
                                      foregroundColor: Colors.white,
                                      minimumSize: const Size.fromHeight(54),
                                      textStyle: const TextStyle(
                                          fontFamily: 'Baloo',
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(17)))),
                              child: button)),
                    ]))),
        builder: (_, t, child) {
          final lift = Curves.easeOutBack.transform(t);
          return Transform.translate(
              offset: Offset(
                  correct ? 0 : math.sin(t * math.pi * 5) * 6 * (1 - t),
                  36 * (1 - lift)),
              child: child);
        });
  }
}
