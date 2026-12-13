import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/cloud_main.dart';
import 'package:playtocode/dev/lab.dart';
import 'package:playtocode/dev_main.dart' show Desk;
import 'package:playtocode/main.dart';
import 'package:playtocode/services/app_state.dart';
import 'package:playtocode/services/classic_sync.dart';
import 'package:playtocode/services/cloud_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestCloud extends CloudService {
  TestCloud() {
    profile = {'name': 'Alex', 'dailyGoal': 10, 'sound': false};
  }
  @override
  String get accountId => 'test';
  @override
  String get accountEmail => 'test@example.com';
  @override
  bool get emailVerified => true;
  int revision = 0;
  String? saved;
  bool offline = false;
  @override
  Future<dynamic> call(String path,
      {String method = 'GET', Map<String, dynamic>? data}) async {
    expect(path, '/saves/classic');
    if (offline) throw Exception('offline');
    if (method == 'PUT') {
      if (data!['revision'] != revision)
        throw Exception('Progress changed on another device.');
      saved = data['snapshot'];
      revision++;
    }
    return {'revision': revision, 'snapshot': saved};
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final json = File('assets/content/classic.json').readAsStringSync();
  final course = Curriculum.fromJson(jsonDecode(json));
  late TestCloud cloud;
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    cloud = TestCloud();
  });
  Future<ClassicSync> open() async {
    final sync = ClassicSync(cloud, AppState.inMemory(course), prefs);
    await sync.open();
    addTearDown(sync.dispose);
    return sync;
  }

  test('Classic preferences and progress survive a fresh login', () async {
    final a = await open();
    a.state.updateProfile('Lina', 15);
    a.state.completedLessonIds.add(course.lessons.first.id);
    a.state.xp = 40;
    a.state.retrySave();
    await a.flush();
    final b = await open();
    expect(b.state.exportBackup(), a.state.exportBackup());
    expect(b.dirty, false);
  });
  test('a stale device never replaces cloud progress silently', () async {
    final a = await open(), b = await open();
    a.state.updateProfile('First', 5);
    await a.flush();
    b.state.updateProfile('Second', 10);
    await b.flush();
    expect(b.conflict, true);
    await b.resolve(useCloud: true);
    expect(b.state.name, 'First');
    expect(b.dirty, false);
  });
  test('an offline change can be retried', () async {
    final a = await open();
    cloud.offline = true;
    a.state.updateProfile('Alex', 15);
    await a.flush();
    expect(a.dirty, true);
    cloud.offline = false;
    await a.flush();
    expect(a.dirty, false);
    expect(jsonDecode(cloud.saved!)['dailyGoal'], 15);
  });
  testWidgets('original Quests, Profile and Lab with change summary',
      (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = await open();
    await t.pumpWidget(MaterialApp(
        theme: playToCodeTheme(),
        home: Builder(
            builder: (c) => Foundry(
                state: s.state,
                cloudPanel: CloudPanel(
                    s,
                    () => Navigator.push(
                        c,
                        MaterialPageRoute<void>(
                            builder: (_) => Desk(Lab(json)))))))));
    await t.pumpAndSettle();
    await t.tap(find.text('Quests').last);
    await t.pumpAndSettle();
    expect(find.text('Daily spark'), findsOneWidget);
    expect(find.text('Reward shop'), findsNothing);
    await t.tap(find.text('Profile'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Open Lab'));
    await t.pumpAndSettle();
    await t.tap(find.text('Open Lab'));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.textContaining('What’s new'), 450,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    expect(find.textContaining('What’s new'), findsOneWidget);
    expect(s.dirty, false);
  });
}
