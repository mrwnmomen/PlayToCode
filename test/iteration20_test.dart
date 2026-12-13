import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/dev/lab.dart';
import 'package:playtocode/screens/lesson_screen.dart';
import 'package:playtocode/services/cloud_service.dart';
import 'package:playtocode/widgets/campaign_islands.dart';
import 'package:playtocode/widgets/streak_flame.dart';
import 'package:playtocode/widgets/verify_email.dart';
import 'package:playtocode/main.dart';

class MockAuth extends CloudService {
  int sent = 0, refreshes = 0;
  bool verified = false;
  @override
  bool get emailVerified => verified;
  @override
  String get accountEmail => 'demo@example.com';
  @override
  int get verificationWait => sent == 0 ? 0 : 60;
  @override
  Future<void> requestEmailVerification() async {
    sent++;
    verificationNotice = 'Check your email';
  }

  @override
  Future<void> refreshVerification() async {
    refreshes++;
    verified = true;
  }
}

void main() {
  final content = File('assets/content/classic.json').readAsStringSync();
  Lab open(String id) {
    final lab = Lab(content);
    final l = lab.state.lessons.firstWhere((l) => l.id == id);
    lab.jump(l, l.questions.length - 1);
    return lab;
  }

  test('milestone flames persist until the next threshold', () {
    for (final (index, day) in StreakFlame.milestones.indexed) {
      expect(StreakFlame.tier(day), index);
      expect(StreakFlame.tier(day - 1), index - 1);
    }
  });
  test('typed drafts and previous mistakes survive a restart', () {
    final s = open('u1-l2').state;
    expect(s.checkAnswer(), false);
    s.typeAnswer('COUT');
    final copy = Lab(content).state;
    expect(copy.importBackup(s.exportBackup()), true);
    expect(copy.session!.typed, 'COUT');
    expect(copy.checkAnswer(), true);
    expect(copy.isCorrect, false);
    copy.nextQuestion();
    expect(copy.session!.retrying, true);
    expect(copy.session!.typed, isEmpty);
    copy.typeAnswer(' cout ');
    expect(copy.checkAnswer(), true);
    expect(copy.isCorrect, true);
  });
  test('pre-update sessions keep their original five questions', () {
    final s = open('u1-l2').state;
    final l = s.lessons.firstWhere((l) => l.id == 'u1-l2');
    s.abandonSession();
    s.startLesson(l);
    s.session!.questionIds.removeLast();
    final saved = s.exportBackup();
    expect(s.importBackup(saved), true);
    expect(s.session!.questionIds.length, 5);
  });
  testWidgets('type an answer without choices', (t) async {
    final s = open('u1-l2').state;
    await t.pumpWidget(
        MaterialApp(theme: playToCodeTheme(), home: LessonScreen(state: s)));
    await t.enterText(find.byType(TextFormField), 'cout');
    await t.pump();
    await t.tap(find.text('Check my line'));
    await t.pumpAndSettle();
    expect(s.isCorrect, true);
  });
  testWidgets('build a nested program using pieces and resume at 320px',
      (t) async {
    t.view.physicalSize = const Size(320, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = open('u5-l3').state;
    final q = s.currentQuestion!;
    await t.pumpWidget(
        MaterialApp(theme: playToCodeTheme(), home: LessonScreen(state: s)));
    expect(s.checkAnswer(), false);
    for (final id in q.correctOrder) {
      final f = find.text(q.options[id]);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
      expect(s.session!.order, contains(id));
      final copy = Lab(content).state;
      expect(copy.importBackup(s.exportBackup()), true);
      expect(copy.session!.order, s.session!.order);
    }
    await t.tap(find.text('Check answer'));
    await t.pumpAndSettle();
    expect(s.isCorrect, true);
    expect(t.takeException(), isNull);
  });
  testWidgets('verify action throttles resends and refreshes status',
      (t) async {
    final auth = MockAuth();
    await t.pumpWidget(MaterialApp(home: Scaffold(body: VerifyEmail(auth))));
    await t.tap(find.text('Verify email'));
    await t.pumpAndSettle();
    expect(auth.sent, 1);
    expect(find.text('Resend in 60s'), findsOneWidget);
    await t.tap(find.textContaining('Check status'));
    await t.pumpAndSettle();
    expect(find.text('Email verified'), findsOneWidget);
    expect(auth.refreshes, 1);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('unit search matches map numbering after input unit', (t) async {
    final s = Lab(content).state;
    await t.pumpWidget(MaterialApp(
        home: Builder(
            builder: (c) => Scaffold(
                body: TextButton(
                    onPressed: () => showSyllabus(c, s),
                    child: const Text('Browse'))))));
    await t.tap(find.text('Browse'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'level 14');
    await t.pumpAndSettle();
    expect(find.textContaining('Bay 3 · Unit 5'), findsOneWidget);
    expect(find.textContaining('Level 14 · Count with for'), findsOneWidget);
    expect(find.textContaining('6 questions'), findsOneWidget);
  });
}
