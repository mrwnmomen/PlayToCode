import 'package:flutter/material.dart';
import 'package:playtocode/main.dart';
import 'package:playtocode/widgets/weekly.dart';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/services/app_state.dart';

void main() {
  testWidgets('review prioritizes a struggling unit and opens its checkpoint',
      (t) async {
    final course = Curriculum.fromJson(
        jsonDecode(File('assets/content/classic.json').readAsStringSync()));
    final state = AppState.inMemory(course)..finishOnboarding('Mina', 5);
    state.completedLessonIds.addAll(course.lessons.take(6).map((l) => l.id));
    final unit = course.units[1];
    state.mistakes.add(unit.lessons.first.questions.first.id);
    await t.pumpWidget(
        MaterialApp(theme: playToCodeTheme(), home: Foundry(state: state)));
    for (final label in ['Profile', 'Classic review']) {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }
    final target = find.byKey(ValueKey('checkpoint-${unit.id}'));
    expect(
        t.getTopLeft(target).dy,
        lessThan(t
            .getTopLeft(
                find.byKey(ValueKey('checkpoint-${course.units.first.id}')))
            .dy));
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
    expect(state.session!.checkpointId, unit.id);
    expect(find.textContaining('CHECKPOINT'), findsOneWidget);
  });

  testWidgets(
      'Weekly offers a worked example and a direct route back to an unfinished level',
      (t) async {
    final course = Curriculum.fromJson(
        jsonDecode(File('assets/content/classic.json').readAsStringSync()));
    final state = AppState.inMemory(course)..finishOnboarding('Mina', 5);
    await t.pumpWidget(
        MaterialApp(theme: playToCodeTheme(), home: Foundry(state: state)));
    Future<void> tap(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap('Weekly');
    final lobby = t.widget<LobbyForm>(find.byType(LobbyForm));
    await t.runAsync(() => lobby.join('SPARK6', 'Mina'));
    await t.pumpAndSettle();
    await tap('Start assignment');
    await tap('Walk through the code');
    expect(find.text('Step 1 of 4'), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await tap('Start forging  →');
    await t.tap(find.byIcon(Icons.close_rounded).first);
    await t.pumpAndSettle();
    await tap('Save & leave');
    await tap('Resume · Question 1 of 4');
    expect(find.text('Check answer'), findsOneWidget);
    expect(state.session, isNull);
  });

  testWidgets(
      'Weekly joins once, ranks local learners and moves review to Profile',
      (t) async {
    final course = Curriculum.fromJson(
        jsonDecode(File('assets/content/classic.json').readAsStringSync()));
    final state = AppState.inMemory(course)..finishOnboarding('Mina', 5);
    await t.pumpWidget(
        MaterialApp(theme: playToCodeTheme(), home: Foundry(state: state)));
    Future<void> tap(Finder f) async {
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await tap(find.text('Weekly'));
    expect(find.text('Lobby code'), findsOneWidget);
    for (final name in ['Mina', 'Aya']) {
      final form = t.widget<LobbyForm>(find.byType(LobbyForm));
      await t.runAsync(() => form.join('SPARK6', name));
      await t.pumpAndSettle();
      expect(find.text('Week 6 · C++ objects'), findsOneWidget);
      if (name == 'Mina') await tap(find.byTooltip('Switch learner or class'));
    }
    await tap(find.text('Classic'));
    await tap(find.text('Weekly'));
    await tap(find.text('Class leaderboard'));
    expect(find.text('Mina'), findsOneWidget);
    expect(find.text('Aya · You'), findsOneWidget);
    expect(find.text('0 / 8'), findsNWidgets(2));
    Navigator.pop(t.element(find.text('Aya · You')));
    await t.pumpAndSettle();
    await tap(find.text('Profile'));
    await tap(find.text('Weekly review'));
    expect(find.text('Start review →'), findsOneWidget);
    expect(state.completedLessonIds, isEmpty);
  });
  test('Weekly preview grades the eight assignment levels independently', () {
    final course = Curriculum.fromJson(jsonDecode(
        File('assets/content/weekly-sample.json').readAsStringSync()));
    final state = AppState.inMemory(course);
    expect(state.lessons.length, 8);
    expect(course.questionById.length, 32);
    for (final lesson in state.lessons) {
      expect(lesson.walkthrough.length, greaterThanOrEqualTo(4));
      expect(lesson.walkthrough.last.state, startsWith('Output'));
      expect(state.startLesson(lesson), isTrue);
      for (final q in lesson.questions) {
        state.selectChoice(q.answer!);
        state.checkAnswer();
        state.nextQuestion();
      }
      expect(state.completedLessonIds, contains(lesson.id));
    }
  });
}
