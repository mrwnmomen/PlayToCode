import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/dev/lab.dart';
import 'package:playtocode/dev_main.dart' show DeveloperApp;
import 'package:playtocode/services/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final raw = File('assets/content/classic.json').readAsStringSync();
  late Lab lab;
  setUp(() {
    SharedPreferences.setMockInitialValues(
        {AppState.storageKey: 'real device data'});
    lab = Lab(raw);
  });

  testWidgets('preview every celebration without changing the learner',
      (t) async {
    final before = lab.state.exportBackup();
    await t.pumpWidget(DeveloperApp(lab));
    await t.pumpAndSettle();
    await t.tap(find.text('Tools'));
    await t.pumpAndSettle();
    await t.tap(find.text('Play all celebrations'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const ValueKey('streak-burst')), findsOneWidget);
    expect(find.byTooltip('Close celebration'), findsOneWidget);
    for (final title in [
      'First spark',
      'Finding your rhythm',
      'Getting warmer',
      'Problem solver',
      'Code explorer',
      'Foundry graduate',
      'Three-day streak',
      'Daily goal met',
      'Perfect round!'
    ]) {
      expect(
          find.descendant(
              of: find.byKey(const ValueKey('award-announcement')),
              matching: find.text(title)),
          findsWidgets);
      await t.pump(const Duration(milliseconds: 2100));
    }
    await t.pumpAndSettle();
    expect(find.byTooltip('Close celebration'), findsNothing);
    expect(lab.state.exportBackup(), before);
  });
  test('sandbox never loads or overwrites learner preferences', () async {
    await expectLater(lab.state.load(), throwsStateError);
    lab.progress(7);
    lab.activity(30, 3);
    lab.seedMistakes(5);
    lab.state.startReview();
    lab.finish(correct: true);
    lab.state.resetProgress();
    await lab.state.flush();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AppState.storageKey), 'real device data');
  });
  test('every question type supports simulated results and resumable snapshots',
      () {
    final seen = <String>{};
    for (final l in lab.state.lessons) {
      for (final (i, q) in l.questions.indexed) {
        if (!seen.add(q.type)) continue;
        lab.jump(l, i);
        lab.save('A');
        lab.grade(false);
        expect(lab.state.mistakes, contains(q.id));
        lab.restore('A');
        expect(lab.state.currentQuestion!.id, q.id);
        expect(lab.state.session!.checked, isFalse);
        lab.grade(true);
        expect(lab.state.isCorrect, isTrue);
        lab.finish(correct: true);
        expect(lab.state.lastResult!.accuracy, 1);
      }
    }
    expect(seen, {'choice', 'output', 'order', 'blank', 'typed', 'blocks'});
    expect(lab.audit(), isEmpty);
  });
  test('time travel, review cap and invalid draft recovery', () {
    lab.activity(7, 10);
    expect(lab.state.streak, 7);
    lab.days++;
    expect(lab.state.todayCount, 0);
    expect(lab.state.streak, 7);
    lab.days++;
    expect(lab.state.streak, 0);
    lab.seedMistakes(12);
    expect(lab.state.startReview(), isTrue);
    lab.finish(correct: true);
    expect(lab.state.mistakes.length, 2);
    final original = lab.state;
    expect(() => lab.loadCourse('{}'), throwsFormatException);
    expect(lab.state, same(original));
    lab.save('B');
    lab.loadCourse(raw);
    lab.restore('B');
    expect(lab.days, 2);
    expect(lab.state.mistakes.length, 2);
  });

  for (final w in [320, 390, 768]) {
    testWidgets('developer tools fit $w and launch the learner preview',
        (t) async {
      t.view.physicalSize = Size(w.toDouble(), 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(DeveloperApp(lab));
      await t.pumpAndSettle();
      Future<void> tap(String name) async {
        final f = find.text(name).first;
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }

      await tap('Halfway');
      expect(lab.state.streak, 7);
      await tap('Open campaign');
      await tap('Back to Lab');
      await tap('Explore');
      await t.enterText(find.byType(TextField), 'quiz tracker');
      await t.pumpAndSettle();
      expect(find.text('Collect valid answers'), findsOneWidget);
      await tap('Collect valid answers');
      await tap('Play lesson');
      await tap('Back to Lab');
      await tap('Session');
      await tap('Grade wrong');
      await tap('Finish correct');
      expect(lab.state.lastResult!.correct, 4);
      await tap('View scorecard');
      await tap('Back to Lab');
      await tap('Tools');
      await tap('Bold text');
      await tap('Open preview');
      await tap('Back to Lab');
    });
  }

  testWidgets('reset streak then answer correctly and continue', (t) async {
    lab.activity(7, 5);
    await t.pumpWidget(DeveloperApp(lab));
    await t.pumpAndSettle();
    Future<void> tap(String text) async {
      final f = find.text(text).first;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }

    await tap('Clear history');
    expect(lab.state.streak, 0);
    await tap('Session');
    await tap('Start next lesson');
    await tap('Resume in app');
    await tap('Inside main');
    await tap('Check answer');
    expect(lab.state.isCorrect, isTrue);
    expect(lab.state.streak, 1);
    expect(lab.state.todayCount, 1);
    expect(find.text('SPARK SECURED'), findsOneWidget);
    await tap('Keep the fire going');
    expect(lab.state.session!.index, 1);
    await tap('Back to Lab');
    expect(lab.state.streak, 1);
  });
}
