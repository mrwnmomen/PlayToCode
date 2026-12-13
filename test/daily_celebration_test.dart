import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/screens/lesson_screen.dart';
import 'package:playtocode/services/app_state.dart';
import 'lesson_widget_test.dart' show practiceState;

void main() {
  testWidgets('only the first lesson scorecard each day celebrates', (t) async {
    final seed = await practiceState();
    var day = DateTime(2026, 12, 12);
    final state = AppState.inMemory(seed.curriculum!, now: () => day);
    final lesson = state.lessons.first;
    final burst = find.byKey(const ValueKey('streak-burst'));
    await t.pumpWidget(MaterialApp(home: LessonScreen(state: state)));

    Future<void> finish(bool expected) async {
      state.selectChoice(1);
      await t.pump();
      await t.tap(find.text('Check answer'));
      await t.pump();
      expect(burst, findsNothing);
      await t.tap(find.text('See my results'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(burst, expected ? findsOneWidget : findsNothing);
      await t.pumpAndSettle();
    }

    state.mistakes.add(lesson.questions.first.id);
    expect(state.startReview(), isTrue);
    await finish(false);
    state.startLesson(lesson);
    await finish(true);
    state.startLesson(lesson);
    await finish(false);
    state.clearActivity();
    expect(state.streak, 0);
    state.startLesson(lesson);
    await finish(true);
    state.startLesson(lesson);
    await finish(false);
    day = day.add(const Duration(days: 1));
    state.startLesson(lesson);
    await finish(true);
  });
}
