import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/main.dart';
import 'package:playtocode/services/app_state.dart';
import 'package:playtocode/widgets/glass_navigation.dart';
import 'package:playtocode/widgets/code_example.dart';
import 'package:playtocode/widgets/campaign_islands.dart';
import 'package:playtocode/widgets/question_heading.dart';
import 'package:playtocode/screens/lesson_screen.dart';
import 'package:playtocode/screens/lesson_intro_screen.dart';

void main() {
  final raw = File('assets/content/classic.json').readAsStringSync();
  final course = Curriculum.fromJson(jsonDecode(raw));

  test('every path dot clears the island, its shadow and the active label', () {
    final weekly = Curriculum.fromJson(jsonDecode(
        File('assets/content/weekly-sample.json').readAsStringSync()));
    final seeds = {
      for (var i = 0; i < 50; i++) i,
      for (final track in [course, weekly])
        for (int i = 0; i < track.lessons.length; i += 6)
          IslandTrail.seedFor(track.lessons[i].id, i ~/ 6 + 1),
    };
    for (var count = 1; count <= 6; count++) {
      for (final seed in seeds) {
        final trail = IslandTrail(count, seed: seed);
        final dots = trail.dots.toList();
        if (count == 1) expect(dots, isEmpty);
        final mascot = IslandTrail.mascotPosition(count) & const Size(102, 102);
        for (var k = 0; k < dots.length; k++) {
          final dot = dots[k];
          for (final other in dots.take(k)) {
            expect((dot - other).distance, greaterThan(13),
                reason: 'dots crowded at $dot and $other for seed $seed');
          }
          final bounds =
              Rect.fromCircle(center: dot, radius: IslandTrail.radius + 2);
          expect(mascot.overlaps(bounds), isFalse);
          expect(
              const Rect.fromLTWH(16, 137, 94, 32).overlaps(bounds), isFalse);
          for (final origin in IslandTrail.positions.take(count)) {
            final tile =
                origin & const Size(IslandTrail.side, IslandTrail.side + 4);
            final label = (origin - const Offset(12, 30)) & const Size(86, 24);
            expect(tile.overlaps(bounds), isFalse,
                reason: 'island at $origin, dot at $dot');
            expect(label.overlaps(bounds), isFalse,
                reason: 'label above $origin, dot at $dot');
          }
        }
        for (var i = 0; i < count - 1; i++) {
          final path = trail.segment(i).toList();
          expect(path.length, greaterThanOrEqualTo(4));
          final chord = path.last - path.first;
          var maxBend = 0.0;
          for (var j = 1; j < path.length; j++) {
            final v = path[j] - path.first;
            final bend =
                (chord.dx * v.dy - chord.dy * v.dx).abs() / chord.distance;
            if (bend > maxBend) maxBend = bend;
            if (j > 1) {
              final incoming = path[j - 1] - path[j - 2];
              final outgoing = path[j] - path[j - 1];
              // Keep successive steps within 45 degrees, including left turns.
              final dotProduct =
                  incoming.dx * outgoing.dx + incoming.dy * outgoing.dy;
              expect(dotProduct / (incoming.distance * outgoing.distance),
                  greaterThan(.7071),
                  reason: 'sharp corner on segment $i, seed $seed');
            }
          }
          expect(maxBend, greaterThan(3),
              reason: 'bend in segment $i of seed $seed');
        }
      }
    }
  });

  test('routes vary between bays and remain stable on replay', () {
    final first = IslandTrail.seedFor(course.lessons.first.id, 1);
    final second = IslandTrail.seedFor(course.lessons[6].id, 2);
    final a = IslandTrail(6, seed: first);
    final b = IslandTrail(6, seed: second);
    expect(a.dots.toList(), IslandTrail(6, seed: first).dots.toList());
    expect(b.shouldRepaint(a), isTrue);
    for (var i = 0; i < 5; i++) {
      expect(a.segment(i).toList(), isNot(equals(b.segment(i).toList())));
    }
  });

  testWidgets('the question is a heading, and help appears only on request',
      (t) async {
    final state = AppState.inMemory(course)..startLesson(course.lessons.first);
    final q = state.currentQuestion!;
    await t.pumpWidget(MaterialApp(
        theme: playToCodeTheme(), home: LessonScreen(state: state)));
    final title = find.descendant(
        of: find.byType(QuestionHeading), matching: find.text(q.prompt));
    expect(t.widget<Text>(title).style!.fontSize, greaterThanOrEqualTo(30));
    expect(find.textContaining('You’ve got this'), findsNothing);
    expect(find.text(q.hint), findsNothing);
    await t.ensureVisible(find.text('Show hint'));
    await t.tap(find.text('Show hint'));
    await t.pumpAndSettle();
    expect(find.text(q.hint), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  test('every example step refers to a real source line and a displayed state',
      () {
    expect(course.lessons.expand((l) => l.walkthrough).length, 208);
    for (final lesson in course.lessons) {
      expect(lesson.walkthrough.length, greaterThanOrEqualTo(3),
          reason: lesson.id);
      for (final step in lesson.walkthrough) {
        expect(lesson.example.split('\n')[step.line - 1].trim(), isNotEmpty);
        expect(step.note, isNotEmpty);
        expect(step.state, isNotEmpty);
      }
    }
    final invalid = jsonDecode(raw);
    invalid['units'][0]['lessons'][0]['walkthrough'][0]['line'] = 2;
    expect(() => Curriculum.fromJson(invalid), throwsFormatException);
  });

  for (final device in [
    (320.0, 640.0, 0.0, 0.0),
    (393.0, 852.0, 59.0, 34.0),
    (430.0, 932.0, 59.0, 34.0)
  ]) {
    testWidgets('map flows under both fixed bars at ${device.$1}', (t) async {
      t.view.physicalSize = Size(device.$1, device.$2);
      t.view.devicePixelRatio = 1;
      t.view.padding = FakeViewPadding(top: device.$3, bottom: device.$4);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPadding);
      final state = AppState.inMemory(course)..finishOnboarding('Marwan', 5);
      await t.pumpWidget(
          MaterialApp(theme: playToCodeTheme(), home: Foundry(state: state)));
      await t.pumpAndSettle();
      final list = find.byKey(const PageStorageKey('campaign'));
      final scroll = t
          .state<ScrollableState>(find
              .descendant(of: list, matching: find.byType(Scrollable))
              .first)
          .position;
      final viewport = t.getRect(list);
      final stats = t.getRect(find.byType(AppBar));
      final menu = t.getRect(find.byType(GlassNavigation));
      expect(viewport.top, 0);
      expect(viewport.bottom, device.$2);
      expect(t.getTopLeft(find.text('FOUNDRY ROAD')).dy,
          greaterThan(stats.bottom));
      expect(t.widget<AppBar>(find.byType(AppBar)).forceMaterialTransparency,
          isTrue);
      final node = find.byKey(const ValueKey('lesson_u1-l2'));
      final y = t.getCenter(node).dy;
      scroll.jumpTo(y - stats.bottom);
      await t.pumpAndSettle();
      expect(t.getRect(node).overlaps(stats), isTrue);
      expect(t.getRect(node).bottom, greaterThan(stats.bottom));
      final later = find.byKey(const ValueKey('lesson_u2-l3'));
      final nextOffset = scroll.pixels + t.getCenter(later).dy - menu.top;
      final crossing =
          nextOffset > 0 ? later : find.byKey(const ValueKey('lesson_u3-l3'));
      scroll.jumpTo(scroll.pixels + t.getCenter(crossing).dy - menu.top);
      await t.pumpAndSettle();
      expect(t.getRect(crossing).overlaps(menu), isTrue);
      expect(t.getRect(crossing).top, lessThan(menu.top));
      scroll.jumpTo(scroll.maxScrollExtent);
      await t.pumpAndSettle();
      final jump = find.byTooltip('Back to current lesson');
      expect(jump, findsOneWidget);
      await t.tap(jump);
      await t.pumpAndSettle();
      expect(t.getRect(node).top, greaterThan(stats.bottom));
      expect(jump, findsNothing);
      scroll.jumpTo(scroll.maxScrollExtent);
      await t.pumpAndSettle();
      expect(
          t.getBottomLeft(find.byKey(const ValueKey('lesson_classic-17-3'))).dy,
          lessThan(menu.top));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets(
      'walking a loop supports next, previous, restart and exit at large text',
      (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final lesson = course.lessons[12];
    await t.pumpWidget(MaterialApp(
        theme: playToCodeTheme(),
        builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(1.6)),
            child: child!),
        home: LessonIntroScreen(
            lesson: lesson, levelNumber: 13, onStart: () {})));
    Future<void> tap(Finder target) async {
      await t.ensureVisible(target);
      await t.tap(target);
      await t.pumpAndSettle();
    }

    await tap(find.text('Walk through the code'));
    expect(find.text('Step 1 of 9'), findsOneWidget);
    await tap(find.text('Next step →'));
    expect(find.text('1 <= 3 → true'), findsOneWidget);
    await tap(find.byTooltip('Previous step'));
    expect(find.text('Step 1 of 9'), findsOneWidget);
    await tap(find.text('Next step →'));
    await tap(find.byTooltip('Restart example'));
    for (var i = 1; i < lesson.walkthrough.length; i++) {
      await tap(find.text('Next step →'));
      expect(find.text(lesson.walkthrough[i].state), findsOneWidget);
    }
    await tap(find.text('Back to lesson'));
    expect(find.byType(LessonIntroScreen), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
      'long C++ tokens fill the actual blank after namespace qualification',
      (t) async {
    final semantics = t.ensureSemantics();
    try {
      await t.pumpWidget(const MaterialApp(
          home: Scaffold(
              body: SizedBox(
                  width: 260,
                  child: CodeExample('auto n = std::___(a,b,pass);',
                      blank: true, inserted: 'count_if')))));
      await t.pumpAndSettle();
      expect(find.text('auto n = std::count_if(a,b,pass);', findRichText: true),
          findsOneWidget);
      expect(
          find.bySemanticsLabel('C++ code: auto n = std::count_if(a,b,pass);'),
          findsOneWidget);
      expect(t.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
