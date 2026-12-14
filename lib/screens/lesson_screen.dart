import '../widgets/block_program.dart';
import '../widgets/order_editor.dart';
import 'lesson_intro_screen.dart';
import '../widgets/code_example.dart';
import '../widgets/question_heading.dart';
import '../widgets/break_sheet.dart';
import '../widgets/answer_feedback.dart';
import '../widgets/streak_burst.dart';
import '../services/lesson_effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../services/app_state.dart';

const _ink = Color(0xFF242442);
const _cream = Color(0xFFFFF8EC);
const _violet = Color(0xFF7958ED);
const _mint = Color(0xFF32C7AC);
const _orange = Color(0xFFFF6638);

/// A complete practice session, including recoverable exit and a real scorecard.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.state});

  final AppState state;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final _hintKey = GlobalKey();
  bool _showHint = false;
  bool _allowExit = false;
  bool _exitDialogOpen = false;

  Future<void> _exit() async {
    if (_exitDialogOpen) return;
    if (widget.state.session == null) {
      _pop();
      return;
    }
    _exitDialogOpen = true;
    final session = widget.state.session!;
    final action = await showBreakSheet(
        context, session.index, session.questionIds.length,
        checked: session.checked);
    _exitDialogOpen = false;
    if (!mounted || action == null) return;
    if (action == 'discard') widget.state.abandonSession();
    _pop();
  }

  void _pop() {
    setState(() => _allowExit = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  static const _paper = Color(0xFFFFFEF9);
  static const _yellow = Color(0xFFFFD449);
  static const _lavender = Color(0xFFE7DEFF);
  static const _paleMint = Color(0xFFD9F6E9);
  static const _muted = Color(0xFF66657E);

  TextStyle _text(double size,
          {Color color = _ink,
          FontWeight weight = FontWeight.w800,
          double? height}) =>
      TextStyle(
        fontFamily: 'Baloo',
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  TextStyle _heading(double size) => TextStyle(
        fontFamily: 'Lilita',
        fontSize: size,
        fontWeight: FontWeight.w600,
        color: _ink,
        height: size == 30 ? 34 / 30 : 28 / 24,
      );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.state,
        builder: (context, _) {
          final session = widget.state.session;
          final question = widget.state.currentQuestion;
          final result = widget.state.lastResult;

          return PopScope(
            canPop: _allowExit || session == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _exit();
            },
            child: Scaffold(
              backgroundColor: _cream,
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: session == null || question == null
                        ? result == null
                            ? _emptyState()
                            : _results(result)
                        : _question(question, session),
                  ),
                ),
              ),
            ),
          );
        },
      );

  Widget _question(Question question, LessonSession session) {
    final blank = question.type == 'blank' || question.isTyped;
    final lessonIndex =
        widget.state.lessons.indexWhere((l) => l.id == session.lessonId);
    final level = session.checkpointId != null
        ? 'CHECKPOINT'
        : lessonIndex < 0
            ? 'REVIEW'
            : 'LEVEL ${(lessonIndex + 1).toString().padLeft(2, '0')}';
    return Column(children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
          child: _toolbar(session)),
      Expanded(
          child: SingleChildScrollView(
        key: ValueKey((question.id, session.retrying)),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (session.retrying)
            Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding:
                    const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
                decoration: BoxDecoration(
                    color: const Color(0xffffe8cb),
                    borderRadius: BorderRadius.circular(14)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.replay_rounded, size: 20, color: _ink),
                  const SizedBox(width: 7),
                  Flexible(child: Text('Previous mistake', style: _text(15)))
                ])),
          QuestionHeading(
              prompt: question.prompt, type: question.type, level: level),
          const SizedBox(height: 20),
          if (!question.isBlocks &&
              question.code != null &&
              question.code!.isNotEmpty) ...[
            CodeExample(question.code!,
                blank: blank,
                inserted: question.isTyped
                    ? (session.typed.isEmpty ? null : session.typed)
                    : session.selectedIndex == null
                        ? null
                        : question.options[session.selectedIndex!]),
            SizedBox(height: blank ? 18 : 16),
          ],
          if (question.isTyped)
            TextFormField(
                key: ValueKey((question.id, session.retrying)),
                initialValue: session.typed,
                readOnly: session.checked,
                maxLength: 80,
                enableSuggestions: false,
                autocorrect: false,
                smartQuotesType: SmartQuotesType.disabled,
                smartDashesType: SmartDashesType.disabled,
                textCapitalization: TextCapitalization.none,
                style:
                    const TextStyle(fontFamily: 'JetBrains Mono', fontSize: 18),
                decoration: InputDecoration(
                    labelText: 'Your code',
                    hintText: 'Type the missing part',
                    counterText: '',
                    filled: true,
                    fillColor: Colors.white,
                    prefixIcon: const Icon(Icons.code_rounded),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18))),
                onChanged: widget.state.typeAnswer)
          else if (question.isBlocks)
            BlockProgram(
                key: ValueKey((question.id, session.retrying)),
                question: question,
                slots: session.order,
                locked: session.checked,
                change: widget.state.setBlocks)
          else if (question.isOrder) ...[
            OrderEditor(
                tray: true,
                key: ValueKey((question.id, session.retrying)),
                lines: question.options,
                order: session.order,
                locked: session.checked,
                change: widget.state.setOrder),
          ] else if (blank)
            LayoutBuilder(
                builder: (context, constraints) => Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (var index = 0;
                            index < question.options.length;
                            index++)
                          SizedBox(
                            width:
                                question.options.every((v) => v.length <= 10) &&
                                        MediaQuery.textScalerOf(context)
                                                .scale(16) <=
                                            19
                                    ? (constraints.maxWidth - 12) / 2
                                    : constraints.maxWidth,
                            child: _choice(
                                text: question.options[index],
                                index: index,
                                selected: session.selectedIndex == index,
                                token: true,
                                onTap: () {
                                  LessonEffects.play(Cue.tap,
                                      sound: widget.state.sound);
                                  widget.state.selectChoice(index);
                                }),
                          )
                      ],
                    ))
          else ...[
            for (var index = 0; index < question.options.length; index++) ...[
              _choice(
                  text: question.options[index],
                  index: index,
                  selected: session.selectedIndex == index,
                  onTap: () {
                    LessonEffects.play(Cue.tap, sound: widget.state.sound);
                    widget.state.selectChoice(index);
                  }),
              if (index < question.options.length - 1)
                const SizedBox(height: 14),
            ],
          ],
          if (!session.checked) ...[
            const SizedBox(height: 14),
            Container(
                width: double.infinity,
                decoration: BoxDecoration(
                    color: _showHint ? const Color(0xffffecc4) : null,
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextButton.icon(
                          style: TextButton.styleFrom(
                              foregroundColor: _ink,
                              alignment: Alignment.centerLeft),
                          onPressed: () {
                            setState(() => _showHint = !_showHint);
                            if (_showHint)
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && _hintKey.currentContext != null)
                                  Scrollable.ensureVisible(
                                      _hintKey.currentContext!,
                                      alignment: 1,
                                      duration: MediaQuery.disableAnimationsOf(
                                              context)
                                          ? Duration.zero
                                          : const Duration(milliseconds: 220));
                              });
                          },
                          icon: const Icon(Icons.lightbulb_outline_rounded,
                              color: _violet, size: 21),
                          label: Text(_showHint ? 'Hide hint' : 'Show hint',
                              style: _text(15))),
                      if (_showHint)
                        Padding(
                            key: _hintKey,
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Semantics(
                                liveRegion: true,
                                child: Text(question.hint,
                                    style: _text(16,
                                        weight: FontWeight.w600, height: 1.4))))
                    ]))
          ],
        ]),
      )),
      if (session.checked)
        _feedback(question, session)
      else
        _footer(
            blank ? 'Check my line' : 'Check answer',
            AppState.ready(question, session)
                ? () {
                    final state = widget.state;
                    FocusScope.of(context).unfocus();
                    if (state.checkAnswer()) {
                      LessonEffects.play(
                          state.isCorrect ? Cue.correct : Cue.retry,
                          sound: state.sound);
                    }
                  }
                : null),
    ]);
  }

  Widget _toolbar(LessonSession session) => SizedBox(
      height: 48,
      child: Row(children: [
        SizedBox(
            width: 46,
            height: 46,
            child: IconButton(
              tooltip: 'Leave lesson',
              onPressed: _exit,
              padding: EdgeInsets.zero,
              iconSize: 22,
              style: IconButton.styleFrom(
                  backgroundColor: _paper,
                  foregroundColor: _ink,
                  side: const BorderSide(color: _ink, width: 2),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10))),
              icon: const Icon(Icons.close_rounded),
            )),
        const SizedBox(width: 14),
        Expanded(
            child: Semantics(
          label:
              'Question ${session.index + 1} of ${session.questionIds.length}',
          child: LessonProgress((session.index + (session.checked ? 1 : 0)) /
              session.questionIds.length),
        )),
        const SizedBox(width: 14),
        // This app has no lives system: use the actual question position here.
        Text('${session.index + 1}/${session.questionIds.length}',
            style: _text(15, color: _ink, weight: FontWeight.w800)),
      ]));

  BoxDecoration _panel(Color color, double radius) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _ink, width: 2));

  Widget _choice(
          {required String text,
          required int index,
          required bool selected,
          required VoidCallback onTap,
          bool token = false}) =>
      _answerTile(index, selected, onTap, token, text);

  Widget _answerTile(
      int index, bool selected, VoidCallback onTap, bool token, String text) {
    final checked = widget.state.session!.checked;
    final right = checked && index == widget.state.currentQuestion!.answer;
    final wrong = checked && selected && !right;
    final accent = right
        ? const Color(0xff178153)
        : wrong
            ? const Color(0xffc13450)
            : _violet;
    return AnimatedScale(
        scale: selected && !checked ? .982 : 1,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 120),
        child: Semantics(
          checked: selected,
          inMutuallyExclusiveGroup: true,
          enabled: !checked,
          onTap: checked ? null : onTap,
          label:
              'Answer ${index + 1}: $text${right ? ", correct" : wrong ? ", incorrect" : ""}',
          excludeSemantics: true,
          child: Material(
            color: right
                ? _paleMint
                : wrong
                    ? const Color(0xffffe2e5)
                    : selected
                        ? _lavender
                        : _paper,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(token ? 20 : 18),
                side: BorderSide(
                    color: right || selected ? accent : const Color(0xffcbc7d8),
                    width: 2)),
            child: InkWell(
              borderRadius: BorderRadius.circular(token ? 20 : 18),
              onTap: checked ? null : onTap,
              child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: token ? 10 : 16, vertical: 10),
                    child: token
                        ? Center(
                            child: Text(text,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontFamily: 'JetBrains Mono',
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: _ink)))
                        : Row(children: [
                            Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: selected || right ? accent : _cream,
                                  borderRadius: BorderRadius.circular(10)),
                              child: right || wrong
                                  ? Icon(
                                      right
                                          ? Icons.check_rounded
                                          : Icons.close_rounded,
                                      color: Colors.white)
                                  : Text(String.fromCharCode(65 + index),
                                      style: _text(16,
                                          color: selected ? Colors.white : _ink,
                                          height: 22 / 16)),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                                child: Text(text,
                                    style: _text(16, height: 22 / 16))),
                          ]),
                  )),
            ),
          ),
        ));
  }

  Widget _footer(String label, VoidCallback? onPressed,
          {Color color = _yellow}) =>
      Container(
        color: _paper,
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              boxShadow: onPressed == null
                  ? null
                  : const [BoxShadow(color: _ink, offset: Offset(0, 4))]),
          child: FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: color,
                foregroundColor: _ink,
                disabledBackgroundColor: const Color(0xFFE9E1D7),
                disabledForegroundColor: _muted,
                minimumSize: const Size(0, 56),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: _ink, width: 2))),
            onPressed: onPressed,
            child: Text(label,
                textAlign: TextAlign.center, style: _text(16, height: 22 / 16)),
          ),
        ),
      );

  Widget _pill(String label, Color color, {IconData? icon}) => Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: color, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: _ink),
            const SizedBox(width: 6)
          ],
          Flexible(
              child: Text(label,
                  style: _text(13, weight: FontWeight.w700, height: 18 / 13))),
        ]),
      );

  Widget _feedback(Question question, LessonSession session) {
    final correct = session.isCorrect;
    final answer = question.solution;
    return AnswerFeedback(
        correct: correct,
        combo:
            session.answers.values.toList().reversed.takeWhile((v) => v).length,
        explanation: question.feedbackFor(session.selectedIndex, session.order),
        solution: correct ? null : answer,
        button: FilledButton(
            onPressed: () {
              setState(() => _showHint = false);
              final result = widget.state.nextQuestion();
              if (result != null) {
                localLessonFeedback(context, widget.state, result);
              }
            },
            child: Text(session.index + 1 == session.questionIds.length
                ? (session.needsRetry ? 'Retry mistakes' : 'See my results')
                : 'Keep the fire going')));
  }

  void _openNext(Lesson next) {
    final state = widget.state;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (intro) => LessonIntroScreen(
        lesson: next,
        levelNumber: state.lessons.indexOf(next) + 1,
        unitTitle: state.curriculum!.units
            .firstWhere((unit) => unit.lessons.contains(next))
            .title,
        onStart: () {
          Navigator.of(intro).pop();
          state.startLesson(next);
        },
      ),
    ));
  }

  Widget _results(LessonResult result) {
    final accuracy =
        result.total == 0 ? 0 : (result.correct / result.total * 100).round();
    final duration =
        '${result.seconds ~/ 60}:${(result.seconds % 60).toString().padLeft(2, '0')}';
    final state = widget.state;
    final next = state.nextLesson;
    final unit = state.curriculum!.units
        .where((u) =>
            u.lessons.last.id == result.lessonId && state.checkpointReady(u))
        .firstOrNull;
    final missed = result.checkpointId == null
        ? state.mistakes.length
        : state.curriculum!.units
            .firstWhere((u) => u.id == result.checkpointId)
            .lessons
            .expand((l) => l.questions)
            .where((q) => state.mistakes.contains(q.id))
            .length;
    final retry = missed > 0;
    final review = retry || next == null;
    void continuePractice() {
      if (review) {
        state.startReview(unitId: result.checkpointId);
        return;
      }
      _openNext(next);
    }

    return Column(children: [
      Expanded(
          child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(children: [
          _pill(
              result.checkpointId != null
                  ? 'CHECKPOINT COMPLETE'
                  : result.review
                      ? 'REVIEW COMPLETE'
                      : 'LESSON COMPLETE',
              _yellow,
              icon: Icons.star_outline_rounded),
          const SizedBox(height: 16),
          SizedBox(
              height: 248,
              width: double.infinity,
              child: LayoutBuilder(builder: (context, constraints) {
                final center = (constraints.maxWidth - 240) / 2;
                return Stack(children: [
                  Positioned(
                      left: center,
                      top: 0,
                      child: TweenAnimationBuilder<double>(
                          duration: MediaQuery.disableAnimationsOf(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 600),
                          tween: Tween(begin: .55, end: 1),
                          curve: Curves.elasticOut,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: SvgPicture.asset(
                              'assets/art/lesson_celebrate.svg',
                              width: 240,
                              height: 240,
                              excludeFromSemantics: true))),
                  for (final piece in [
                    (0.025, 30.0, _violet, 0.44),
                    (0.84, 48.0, _mint, -0.52),
                    (0.125, 190.0, _orange, 0.44),
                    (0.83, 182.0, _yellow, -0.52),
                    (0.34, 4.0, _mint, 0.44),
                    (0.70, 6.0, _orange, -0.52)
                  ])
                    Positioned(
                        left: constraints.maxWidth * piece.$1,
                        top: piece.$2,
                        child: Transform.rotate(
                            angle: piece.$4,
                            child: Container(
                                width: 8,
                                height: 18,
                                decoration: BoxDecoration(
                                    color: piece.$3,
                                    borderRadius: BorderRadius.circular(4))))),
                ]);
              })),
          const SizedBox(height: 16),
          Text(result.accuracy == 1 ? 'Perfect round!' : 'Keep practicing!',
              style: _heading(30), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(
              'You answered ${result.correct} of ${result.total} questions correctly on the first try.',
              textAlign: TextAlign.center,
              style: _text(16,
                  color: _muted, weight: FontWeight.w400, height: 23 / 16)),
          const SizedBox(height: 16),
          if (result.checkpointId != null)
            Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                    'Unit best · ${state.checkpointBest(result.checkpointId!)}/5',
                    style: _heading(21))),
          Row(children: [
            Expanded(
                child: _stat('+${result.xpEarned}', 'XP earned',
                    Icons.bolt_outlined, _yellow)),
            const SizedBox(width: 12),
            Expanded(
                child: _stat('$accuracy%', 'accuracy', Icons.gps_fixed_rounded,
                    _paleMint)),
            const SizedBox(width: 12),
            Expanded(
                child: _stat(
                    duration, 'minutes', Icons.schedule_rounded, _lavender)),
          ]),
          const SizedBox(height: 16),
          Semantics(
              button: true,
              child: GestureDetector(
                  onTap: continuePractice,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 84),
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                        color: _violet,
                        borderRadius: BorderRadius.circular(22)),
                    child: Row(children: [
                      Icon(
                          review
                              ? Icons.replay_rounded
                              : Icons.auto_stories_rounded,
                          color: _yellow,
                          size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(
                                retry
                                    ? 'RETRY MISSED QUESTIONS'
                                    : review
                                        ? 'KEEP PRACTICING'
                                        : 'NEXT LESSON',
                                style:
                                    _text(11, color: _yellow, height: 15 / 11)),
                            const SizedBox(height: 4),
                            Text(
                                retry
                                    ? 'Review ${missed.clamp(1, 10)} ${missed == 1 ? "question" : "questions"}'
                                    : next?.title ?? 'Mixed practice',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontFamily: 'Lilita',
                                    fontSize: 20,
                                    height: 24 / 20,
                                    color: Colors.white)),
                          ])),
                      const Icon(Icons.arrow_forward_rounded,
                          color: Colors.white),
                    ]),
                  ))),
          if (unit != null)
            Padding(
                padding: const EdgeInsets.only(top: 14),
                child: OutlinedButton.icon(
                    onPressed: () => state.startCheckpoint(unit.id),
                    icon: const Icon(Icons.flag_rounded),
                    label: const Text('Try the unit checkpoint'))),
          if (retry && next != null)
            TextButton(
                onPressed: () => _openNext(next),
                child: Text('Continue to ${next.title}')),
          const SizedBox(height: 16),
          Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  '${widget.state.streak}-day streak alive. Hex is proud of you.',
                  style: _text(13,
                      color: _muted,
                      weight: FontWeight.w700,
                      height: 18 / 13))),
        ]),
      )),
      _footer('Back to my foundry', _pop),
    ]);
  }

  Widget _stat(String value, String label, IconData icon, Color color) =>
      Container(
        constraints: const BoxConstraints(minHeight: 96),
        padding: const EdgeInsets.all(10),
        decoration: _panel(color, 18),
        child: Column(children: [
          Icon(icon, color: _ink, size: 20),
          const SizedBox(height: 3),
          FittedBox(
              fit: BoxFit.scaleDown, child: Text(value, style: _heading(24))),
          const SizedBox(height: 3),
          Text(label,
              style: _text(11, color: _muted, height: 15 / 11), maxLines: 1),
        ]),
      );

  Widget _emptyState() => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Your next lesson is waiting.', style: _heading(24)),
          const SizedBox(height: 20),
          FilledButton(onPressed: _pop, child: const Text('Back to my path')),
        ]),
      );
}
