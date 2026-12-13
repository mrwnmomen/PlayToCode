import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/main.dart';
import 'package:playtocode/services/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _seed({bool onboarded = true}) async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  final lessons = List.generate(
      2,
      (index) => Lesson(
            id: 'lesson_$index',
            title: index == 0 ? 'First lesson' : 'Locked lesson',
            description: 'A small programming challenge.',
            intro: 'Learn a new concept.',
            example: 'int count = 2;',
            concepts: ['variables'],
            questions: [
              Question(
                  id: 'question_$index',
                  type: 'choice',
                  prompt: 'What is count?',
                  options: ['1', '2'],
                  answer: 1,
                  hint: 'Read the value.',
                  explanation: 'The assigned value is 2.')
            ],
          ));
  await state.load(
      curriculum: Curriculum(id: 'course', title: 'Course', units: [
    Unit(
        id: 'unit',
        title: 'Getting started',
        description: 'Start with the basics.',
        lessons: lessons)
  ]));
  if (onboarded) state.finishOnboarding('Mina', 5);
  await state.flush();
  return state;
}

Widget _app(AppState state) => MaterialApp(
      home: ListenableBuilder(
          listenable: state,
          builder: (_, __) =>
              state.onboarded ? Foundry(state: state) : Welcome(state: state)),
    );

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 250,
        scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Onboarding saves name and selected daily goal', (tester) async {
    final state = await _seed(onboarded: false);
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text("Let's play →"));
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Sam');
    await _tapVisible(tester, find.text('10 questions'));
    await _tapVisible(tester, find.text('Enter my foundry →'));
    expect(state.onboarded, isTrue);
    expect(state.name, 'Sam');
    expect(state.dailyGoal, 10);
    expect(find.byType(Foundry), findsOneWidget);
    expect(tester.takeException(), isNull);
    await state.flush();
  });

  testWidgets('Profile edits name and goal with persisted values',
      (tester) async {
    final state = await _seed();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Name & daily goal'));
    await tester.enterText(find.byType(TextField), 'Alex');
    await tester.tap(find.text('15 / day'));
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();
    expect(state.name, 'Alex');
    expect(state.dailyGoal, 15);
    expect(state.name, 'Alex');
    expect(find.text('15 questions per day'), findsOneWidget);
    await state.flush();
    final restored = AppState();
    await restored.load(curriculum: state.curriculum);
    expect(restored.name, 'Alex');
    expect(restored.dailyGoal, 15);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Locked lesson cannot start until preceding lesson completes',
      (tester) async {
    final state = await _seed();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('lesson_lesson_1')));
    expect(state.session, isNull);
    expect(find.text('Start forging  →'), findsNothing);
    expect(state.isUnlocked(state.lessons[1]), isFalse);
    state.startLesson(state.lessons.first);
    state.selectChoice(1);
    state.checkAnswer();
    state.nextQuestion();
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const ValueKey('lesson_lesson_1')));
    expect(find.text('Start forging  →'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await state.flush();
  });

  testWidgets('Quests shows daily attempts and completed lesson milestone',
      (tester) async {
    final state = await _seed();
    state.startLesson(state.lessons.first);
    state.selectChoice(1);
    state.checkAnswer();
    state.nextQuestion();
    await state.flush();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quests'));
    await tester.pumpAndSettle();
    expect(find.text('Your achievements'), findsOneWidget);
    expect(find.text('1/5 questions'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('First spark'),180,scrollable:find.byType(Scrollable).first);
    expect(find.text('First spark'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'Backup restore rejects invalid data then restores valid progress',
      (tester) async {
    final state = await _seed();
    state.startLesson(state.lessons.first);
    state.selectChoice(1);
    state.checkAnswer();
    state.nextQuestion();
    await state.flush();
    final backup = state.exportBackup();
    state.resetProgress();
    await state.flush();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Restore a backup'));
    await tester.enterText(find.byType(TextField), 'bad json');
    await tester.tap(find.widgetWithText(FilledButton, 'Restore backup'));
    await tester.pumpAndSettle();
    expect(state.xp, 0);
    expect(find.text('This backup is invalid. Your progress was not changed.'),
        findsOneWidget);
    await tester.enterText(find.byType(TextField), backup);
    await tester.tap(find.widgetWithText(FilledButton, 'Restore backup'));
    await tester.pumpAndSettle();
    expect(state.xp, 40);
    expect(state.completedLessonIds, contains('lesson_0'));
    expect(tester.takeException(), isNull);
    await state.flush();
  });
  testWidgets('Reset is confirmed and clears learning progress',
      (tester) async {
    final state = await _seed();
    state.startLesson(state.lessons.first);
    state.selectChoice(1);
    state.checkAnswer();
    state.nextQuestion();
    await state.flush();
    await tester.pumpWidget(_app(state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Reset learning progress'));
    await tester.tap(find.text('Keep my progress'));
    await tester.pumpAndSettle();
    expect(state.xp, 40);
    await _tapVisible(tester, find.text('Reset learning progress'));
    await tester.tap(find.text('Reset everything'));
    await tester.pumpAndSettle();
    expect(state.xp, 0);
    expect(state.completedLessonIds, isEmpty);
    expect(state.todayCount, 0);
    expect(tester.takeException(), isNull);
    await state.flush();
  });
}
