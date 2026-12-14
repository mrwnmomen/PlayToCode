import 'package:playtocode/widgets/mistake_notebook.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:playtocode/screens/lesson_screen.dart';
import 'package:playtocode/services/app_state.dart';

Future<AppState> practiceState({bool order = false}) async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  final question = Question(
    id: 'q',
    type: order ? 'order' : 'choice',
    prompt: order ? 'Arrange the steps' : 'Choose the answer',
    options: const ['First', 'Second'],
    answer: order ? null : 1,
    correctOrder: order ? [1, 0] : [],
    optionFeedback: order
        ? []
        : ['First comes too early.', 'The second option is correct.'],
    hint: 'Think about the second option.',
    explanation: 'The second option is correct.',
  );
  final lesson = Lesson(
      id: 'l',
      title: 'Lesson',
      description: 'Description',
      intro: 'Intro',
      example: 'Example',
      concepts: [],
      questions: [question]);
  await state.load(
      curriculum: Curriculum(id: 'c', title: 'Course', units: [
    Unit(id: 'u', title: 'Unit', description: 'Description', lessons: [lesson])
  ]));
  state.startLesson(lesson);
  await state.flush();
  return state;
}

void main() {
  testWidgets(
      'notebook keeps corrected questions and retries without extra lesson XP',
      (t) async {
    final s = await practiceState();
    s.selectChoice(0);
    expect(s.checkAnswer(), true);
    expect(s.retryMistake('q'), false);
    s.nextQuestion();
    s.selectChoice(1);
    s.checkAnswer();
    s.nextQuestion();
    expect(s.mistakes, isEmpty);
    final copy = await practiceState();
    expect(copy.importBackup(s.exportBackup()), true);
    expect(copy.mistakeHistory, contains('q'));
    String? picked;
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                body: TextButton(
                    onPressed: () async {
                      picked = await Navigator.of(context).push<String>(
                          MaterialPageRoute(
                              builder: (_) => MistakeNotebook(state: copy)));
                    },
                    child: const Text('Open'))))));
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Choose the answer'), findsOneWidget);
    await t.tap(find.text('Answer and explanation'));
    await t.pumpAndSettle();
    expect(find.text('The second option is correct.'), findsOneWidget);
    await t.ensureVisible(find.text('Try this question'));
    await t.tap(find.text('Try this question'));
    await t.pumpAndSettle();
    expect(picked, 'q');
    expect(copy.retryMistake(picked!), true);
    copy.selectChoice(1);
    expect(copy.checkAnswer(), true);
    expect(copy.nextQuestion()!.xpEarned, 0);
    expect(copy.xp, 40);
    copy.resetProgress();
    expect(copy.mistakeHistory, isEmpty);
    await copy.flush();
    await s.flush();
  });

  test('restore a partial compiler draft without losing a placed line',
      () async {
    final state = await practiceState(order: true);
    state.session!.order = [-1, 0];
    final copy = await practiceState(order: true);
    expect(copy.importBackup(state.exportBackup()), isTrue);
    expect(copy.session!.order, [1, 0]);
    expect(copy.session!.checked, isFalse);
    expect(copy.checkAnswer(), isTrue);
    expect(copy.isCorrect, isTrue);
    await copy.flush();
  });

  testWidgets('drag a code line and undo the move', (t) async {
    final state = await practiceState(order: true);
    await t.pumpWidget(MaterialApp(home: LessonScreen(state: state)));
    await t.pumpAndSettle();
    await t.timedDrag(find.text('First'), const Offset(0, 100),
        const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(state.session!.order, [1, 0]);
    await t.tap(find.text('Undo'));
    await t.pumpAndSettle();
    expect(state.session!.order, [0, 1]);
    await state.flush();
  });

  testWidgets('a wrong choice gets its own explanation and direct retry',
      (tester) async {
    final state = await practiceState();
    await tester.pumpWidget(MaterialApp(home: LessonScreen(state: state)));
    Future<void> tap(String text) async {
      final target = find.text(text);
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('First');
    await tap('Check answer');
    expect(find.text('First comes too early.'), findsOneWidget);
    await tap('Retry mistakes');
    expect(find.text('Previous mistake'), findsOneWidget);
    expect(state.session!.retrying, isTrue);
    expect(state.session!.selectedIndex, isNull);
    expect(state.xp, 0);
    await tap('Second');
    await tap('Check answer');
    await tap('See my results');
    expect(state.xp, 40);
    expect(state.mistakes, isEmpty);
    await state.flush();
  });
  testWidgets('Lesson and results fit a narrow viewport with large text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await practiceState(order: true);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.8)),
        child: child!,
      ),
      home: LessonScreen(state: state),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byTooltip('Move line 2 up'));
    await tester.tap(find.byTooltip('Move line 2 up'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('See my results'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await state.flush();
  });

  testWidgets('Choice requires selection and completion shows earned results',
      (tester) async {
    final state = await practiceState();
    await tester.pumpWidget(MaterialApp(home: LessonScreen(state: state)));
    await tester.pumpAndSettle();
    final check = find.widgetWithText(FilledButton, 'Check answer');
    expect(tester.widget<FilledButton>(check).onPressed, isNull);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    await tester.tap(check);
    await tester.pumpAndSettle();
    expect(state.session!.isCorrect, isTrue);
    await tester.tap(find.text('See my results'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('+40'), findsOneWidget);
    expect(state.session, isNull);
    expect(tester.takeException(), isNull);
    await state.flush();
    state.dispose();
  });

  testWidgets('Order controls alter the answer and grading uses new order',
      (tester) async {
    final state = await practiceState(order: true);
    await tester.pumpWidget(MaterialApp(home: LessonScreen(state: state)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Move line 2 up'));
    await tester.pumpAndSettle();
    expect(state.session!.order, [1, 0]);
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();
    expect(state.session!.isCorrect, isTrue);
    expect(state.session!.checked, isTrue);
    expect(find.byTooltip('Move line 1 down'), findsNothing);
    expect(tester.takeException(), isNull);
    await state.flush();
    state.dispose();
  });

  testWidgets('Save and leave preserves the selected answer for resume',
      (tester) async {
    final state = await practiceState();
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (context) => Scaffold(
                body: TextButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => LessonScreen(state: state))),
                    child: const Text('Start'))))));
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Second'));
    await tester.tap(find.byTooltip('Leave lesson'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & leave'));
    await tester.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(state.session!.selectedIndex, 1);
    expect(tester.takeException(), isNull);
    await state.flush();
    state.dispose();
  });
}
