import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/widgets/streak_burst.dart';
import 'package:playtocode/services/lesson_effects.dart';

void main() {
  testWidgets(
      'only increases celebrate, replace cleanly, send haptics and expire',
      (tester) async {
    final pulses = <String>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate')
        pulses.add(call.arguments as String);
      return null;
    });
    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: Text('lesson'))));
    final c = tester.element(find.text('lesson'));
    bool show(int old, int value) =>
        celebrateStreak(c, old, value, sound: false);
    expect(show(1, 1), isFalse);
    expect(show(4, 0), isFalse);
    expect(pulses, isEmpty);
    expect(show(0, 1), isTrue);
    expect(show(1, 2), isTrue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byKey(const ValueKey('streak-burst')), findsOneWidget);
    expect(pulses,
        ['HapticFeedbackType.heavyImpact', 'HapticFeedbackType.heavyImpact']);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('streak-burst')), findsNothing);
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });
  testWidgets(
      'reduced motion shows the final value immediately at narrow width',
      (t) async {
    t.view.physicalSize = const Size(320, 660);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(const MaterialApp(
        home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Text('lesson'))));
    celebrateStreak(t.element(find.text('lesson')), 99, 100, sound: false);
    await t.pump();
    expect(find.text('100'), findsOneWidget);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
  testWidgets('each cue has a bundled PCM wave', (_) async {
    for (final cue in Cue.values) {
      final data = await rootBundle.load('assets/sounds/${cue.name}.wav');
      expect(data.getUint32(0), 0x52494646);
      expect(data.getUint16(20, Endian.little), 1);
      expect(data.getUint32(24, Endian.little), 44100);
      expect(data.lengthInBytes, greaterThan(8000));
    }
  });
}
