import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/curriculum.dart';
import '../widgets/code_example.dart';

/// A complete lesson preview with its real teaching text and example available.
class LessonIntroScreen extends StatelessWidget {
  const LessonIntroScreen({
    super.key,
    required this.lesson,
    required this.onStart,
    this.levelNumber,
    this.unitTitle,
    this.alreadyComplete = false,
    this.startLabel,
    this.questionCount,
  });

  final Lesson lesson;
  final VoidCallback onStart;
  final int? levelNumber;
  final String? unitTitle;
  final bool alreadyComplete;
  final String? startLabel;
  final int? questionCount;

  static const _cream = Color(0xFFFFF8EC);
  static const _paper = Color(0xFFFFFEF9);
  static const _ink = Color(0xFF242442);
  static const _violet = Color(0xFF7958ED);
  static const _peach = Color(0xFFFFE0C9);
  static const _yellow = Color(0xFFFFD449);
  static const _muted = Color(0xFF66657E);

  TextStyle _text(double size,
          {Color color = _ink,
          FontWeight weight = FontWeight.w800,
          double? height}) =>
      TextStyle(
        fontFamily: 'Baloo',
        fontSize: size,
        color: color,
        fontWeight: weight,
        height: height,
      );

  @override
  Widget build(BuildContext context) {
    final level = levelNumber?.toString().padLeft(2, '0');
    return Scaffold(
      backgroundColor: _cream,
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Column(children: [
          Expanded(
              child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(
                    tooltip: 'Back to campaign',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded, color: _ink)),
                const SizedBox(width: 6),
                Expanded(
                    child: Text(unitTitle ?? 'Lesson',
                        style: _text(14, color: _violet, height: 1.3))),
              ]),
              const SizedBox(height: 12),
              Container(
                  padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
                  decoration: BoxDecoration(
                      color: _peach,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _ink, width: 2)),
                  child: Row(children: [
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(
                              alreadyComplete
                                  ? 'PRACTICE'
                                  : level == null
                                      ? 'LESSON'
                                      : 'LEVEL $level',
                              style: _text(12)),
                          const SizedBox(height: 6),
                          Text(lesson.title,
                              style: const TextStyle(
                                  fontFamily: 'Lilita',
                                  fontSize: 27,
                                  height: 1.1,
                                  color: _ink)),
                        ])),
                    const SizedBox(width: 8),
                    if (MediaQuery.textScalerOf(context).scale(16) < 24)
                      SvgPicture.asset('assets/art/lesson_intro_wave.svg',
                          width:
                              MediaQuery.sizeOf(context).width < 370 ? 64 : 90,
                          excludeFromSemantics: true),
                  ])),
              const SizedBox(height: 14),
              Wrap(spacing: 18, runSpacing: 8, children: [
                if (!alreadyComplete) _fact(Icons.bolt_rounded, '+40 XP'),
                if ((questionCount ?? lesson.questions.length) > 0)
                  _fact(Icons.layers_rounded,
                      '${questionCount ?? lesson.questions.length} ${(questionCount ?? lesson.questions.length) == 1 ? "question" : "questions"}'),
              ]),
              const SizedBox(height: 18),
              Text(lesson.description, style: _text(18, height: 1.32)),
              const SizedBox(height: 12),
              for (final paragraph in lesson.intro.split('\n\n')) ...[
                Text(paragraph,
                    style: _text(16,
                        color: const Color(0xff454361),
                        weight: FontWeight.w500,
                        height: 1.44)),
                const SizedBox(height: 14),
              ],
              if (lesson.example.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Worked example', style: _text(19)),
                const SizedBox(height: 8),
                CodeExample(lesson.example, allowCopy: true),
                if (lesson.walkthrough.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _walkButton(context),
                ],
              ],
              if (lesson.concepts.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text('What you’ll practice', style: _text(16)),
                const SizedBox(height: 6),
                Text(lesson.concepts.join('  ·  '),
                    style: _text(15,
                        color: _muted, weight: FontWeight.w600, height: 1.4)),
              ],
            ]),
          )),
          Container(
            color: _paper,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: _ink, offset: Offset(0, 4))
                  ]),
              child: FilledButton(
                onPressed: onStart,
                style: FilledButton.styleFrom(
                    backgroundColor: _yellow,
                    foregroundColor: _ink,
                    minimumSize: const Size(0, 56),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: _ink, width: 2))),
                child: Text(
                    startLabel ??
                        (alreadyComplete
                            ? 'Practice again  →'
                            : 'Start forging  →'),
                    textAlign: TextAlign.center,
                    style: _text(16, height: 22 / 16)),
              ),
            ),
          ),
        ]),
      ))),
    );
  }

  Widget _fact(IconData icon, String value) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: _violet, size: 21),
        const SizedBox(width: 4),
        Flexible(child: Text(value, style: _text(15))),
      ]);
  Widget _walkButton(BuildContext context) => OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xff6541b8),
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: Color(0xff6541b8), width: 1.5)),
        icon: const Icon(Icons.play_circle_rounded),
        label: const Text('Walk through the code'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => CodeWalkthrough(lesson))),
      );
}
