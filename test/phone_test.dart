import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/screens/online_portal.dart';
import 'connected_widget_test.dart' show HomeCloud;

void main() {
  for (final width in [320, 390, 768]) {
    testWidgets('Campaign browser at $width logical pixels', (tester) async {
      tester.view.physicalSize = Size(width.toDouble(), 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await (FontLoader('Baloo')
            ..addFont(rootBundle.load('assets/fonts/Baloo2.ttf')))
          .load();
      await (FontLoader('Lilita')
            ..addFont(rootBundle
                .load('assets/fonts/lilitaone-LilitaOne-Regular.ttf')))
          .load();
      await (FontLoader('MaterialIcons')
            ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
          .load();
      final cloud = HomeCloud();
      cloud.profile!['xp'] = 2040;
      await tester.pumpWidget(MaterialApp(
          theme: ThemeData(
              fontFamily: 'Baloo',
              textTheme: const TextTheme(
                  headlineMedium:
                      TextStyle(fontFamily: 'Lilita', fontSize: 28))),
          home: LearningHome(cloud: cloud)));
      await tester.pumpAndSettle();
      final browse = find.text('Browse lessons');
      await tester.ensureVisible(browse);
      await tester.pumpAndSettle();
      await tester.tap(browse);
      await tester.pumpAndSettle();
      expect(find.text('1. First steps'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'no-such-topic');
      await tester.pumpAndSettle();
      expect(find.textContaining('No lessons found'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('1. First steps'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
