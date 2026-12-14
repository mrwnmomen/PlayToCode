import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playtocode/screens/online_portal.dart';
import 'package:playtocode/screens/lesson_intro_screen.dart';
import 'package:playtocode/services/cloud_service.dart';

class FakeCloud extends CloudService {
  int registrations = 0;
  final calls = <String>[];
  final List<Map<String, dynamic>> submitted = [];
  @override
  Future<void> register(String name, String email, String password) async {
    registrations++;
  }

  @override
  Future<dynamic> call(String path,
      {String method = 'GET', Map<String, dynamic>? data}) async {
    calls.add('$method $path');
    submitted.add(data ?? {});
    return {
      'correct': false,
      'explanation': 'Two is the stored value.',
      'correctAnswer': 1,
      'finished': true,
      'index': 1,
      'score': 0,
      'total': 1,
      'xpEarned': 40,
      'gemsEarned': 10
    };
  }
}

void main() {
  testWidgets(
      'Cloud Weekly joins a specific published week without loading the portal',
      (tester) async {
    final cloud = HomeCloud();
    cloud.profile!['role'] = 'instructor';
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(body: LearningHome(cloud: cloud, weeklyOnly: true))));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'ABCDEF1234');
    await tester.ensureVisible(find.text('Join a class'));
    await tester.tap(find.text('Join a class'));
    await tester.pumpAndSettle();
    expect(cloud.requests,
        contains('/classes/class1/campaigns/week1?view=learner'));
    expect(cloud.requests, isNot(contains('/classic')));
    expect(cloud.requests, isNot(contains('/league')));
    expect(find.text('Class leaderboard'), findsOneWidget);
  });

  testWidgets(
      'system back saves the ungraded online selection for the same question',
      (tester) async {
    final cloud = FakeCloud();
    final data = <String, dynamic>{
      'id': 's',
      'index': 1,
      'total': 3,
      'draft': 1,
      'question': {
        'id': 'q',
        'type': 'choice',
        'prompt': 'Pick a number',
        'options': ['A', 'B'],
        'hint': 'Pick one.'
      }
    };
    await tester.pumpWidget(MaterialApp(
        home: Builder(
            builder: (c) => Scaffold(
                body: TextButton(
                    onPressed: () => Navigator.push(
                        c,
                        MaterialPageRoute(
                            builder: (_) =>
                                OnlineLesson(cloud: cloud, session: data))),
                    child: const Text('Resume'))))));
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Check answer'))
            .onPressed,
        isNotNull);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save & leave'));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);
    expect(cloud.submitted.single, {'index': 1, 'answer': 1});
    expect(cloud.calls.single, 'PUT /sessions/s/draft');
  });
  testWidgets(
      'lesson completion refreshes the leaderboard without a manual refresh',
      (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      final cloud = HomeCloud();
      await tester.pumpWidget(MaterialApp(home: LearningHome(cloud: cloud)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Continue learning'));
      await tester.tap(find.text('Continue learning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Start lesson'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('C++ code: int n=2;'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, '2'));
      await tester.pump();
      await tester.tap(find.text('Check answer'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Back to campaign'), 140,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Back to campaign'));
      await tester.pumpAndSettle();
      expect(cloud.leagueReads, greaterThanOrEqualTo(2));
      await tester.tap(find.text('League'));
      await tester.pumpAndSettle();
      expect(find.text('40 XP'), findsOneWidget);
      await tester.tap(find.text('Join the weekly league'));
      await tester.pumpAndSettle();
      expect(cloud.profile!['leagueOptIn'], true);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
  testWidgets('continue learning opens the next incomplete level',
      (tester) async {
    final cloud = HomeCloud();
    final unit = (cloud.course['units'] as List).first as Map<String, dynamic>;
    final first = (unit['lessons'] as List).first as Map<String, dynamic>;
    unit['lessons'] = [
      first,
      {...first, 'id': 'next', 'title': 'Next lesson'}
    ];
    cloud.profile!['completed'] = ['classic:l'];
    await tester.pumpWidget(MaterialApp(home: LearningHome(cloud: cloud)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Continue learning'));
    await tester.tap(find.text('Continue learning'));
    await tester.pumpAndSettle();
    expect(
        find.widgetWithText(LessonIntroScreen, 'Next lesson'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'weekly map labels use actual units for an eight-level single unit',
      (tester) async {
    final cloud = HomeCloud();
    final unit = (cloud.course['units'] as List).first as Map<String, dynamic>;
    final original = (unit['lessons'] as List).first as Map<String, dynamic>;
    unit['lessons'] = [
      for (var i = 0; i < 8; i++)
        {...original, 'id': 'l$i', 'title': 'Lesson $i'}
    ];
    await tester.pumpWidget(MaterialApp(home: LearningHome(cloud: cloud)));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('BAY 1 · UNIT 1'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('BAY 1 · UNIT 1'), findsOneWidget);
    expect(find.text('BAY 2 · UNIT 1'), findsOneWidget);
    expect(find.textContaining('UNITS 3–4'), findsNothing);
  });

  testWidgets(
      'mobile learner joins an instructor class and opens a published campaign',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cloud = HomeCloud();
    await tester.pumpWidget(MaterialApp(home: LearningHome(cloud: cloud)));
    await tester.pumpAndSettle();
    expect(find.text('Classic Campaign'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'LOBBY123');
    await tester.ensureVisible(find.text('Join a class'));
    await tester.tap(find.text('Join a class'));
    await tester.pumpAndSettle();
    expect(cloud.requests, contains('/classes/class1/campaigns/week1'));
    await tester.ensureVisible(find.text('Class leaderboard'));
    await tester.tap(find.text('Class leaderboard'));
    await tester.pumpAndSettle();
    expect(find.text('Ada · You'), findsOneWidget);
    Navigator.pop(tester.element(find.text('Ada · You')));
    await tester.pumpAndSettle();
    expect(find.text('C++ adventure'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'connected profile saves name, daily goal and unlocked customization',
      (tester) async {
    final cloud = HomeCloud();
    await tester.pumpWidget(MaterialApp(
        home: ListenableBuilder(
            listenable: cloud,
            builder: (_, __) => LearningHome(cloud: cloud))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Due for review · 3'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    await tester.tap(find.text('Display name'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Grace');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(cloud.profile!['name'], 'Grace');
    await tester.tap(find.widgetWithText(ChoiceChip, '15'));
    await tester.pumpAndSettle();
    expect(cloud.profile!['dailyGoal'], 15);
    await tester.scrollUntilVisible(
        find.widgetWithText(ChoiceChip, 'ocean'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.widgetWithText(ChoiceChip, 'ocean'));
    await tester.pumpAndSettle();
    expect(cloud.profile!['theme'], 'ocean');
    expect(tester.takeException(), isNull);
  });
  testWidgets('account validates input and submits registration once',
      (tester) async {
    final cloud = FakeCloud();
    await tester.pumpWidget(MaterialApp(home: AccountScreen(cloud: cloud)));
    await tester.ensureVisible(find.text('New here? Create an account'));
    await tester.tap(find.text('New here? Create an account'));
    await tester.pump();
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(cloud.registrations, 0);
    expect(find.text('Enter your name'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).at(0), 'Ada');
    await tester.enterText(find.byType(TextFormField).at(1), 'ada@example.com');
    await tester.enterText(
        find.byType(TextFormField).at(2), 'StrongPassword123!');
    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(cloud.registrations, 1);
  });
  testWidgets(
      'connected lesson sends selection to server and displays returned correction',
      (tester) async {
    final cloud = FakeCloud();
    cloud.profile = {'sound': false};
    await tester.pumpWidget(MaterialApp(
        home: OnlineLesson(cloud: cloud, session: {
      'id': 'test',
      'total': 1,
      'question': {
        'id': 'q',
        'type': 'choice',
        'prompt': 'What is n?',
        'code': 'int n=2;',
        'options': ['1', '2', '3', '4'],
        'hint': 'Read the initializer.'
      }
    })));
    expect(
        tester
            .widget<FilledButton>(
                find.widgetWithText(FilledButton, 'Check answer'))
            .onPressed,
        isNull);
    await tester.tap(find.widgetWithText(OutlinedButton, '1'));
    await tester.pump();
    await tester.tap(find.text('Check answer'));
    await tester.pumpAndSettle();
    expect(cloud.submitted.single, {'index': 0, 'answer': 0});
    await tester.scrollUntilVisible(find.text('Correct answer: 2'), 120,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Correct answer: 2'), findsOneWidget);
    expect(find.text('Two is the stored value.'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -450));
    await tester.pumpAndSettle();
    expect(find.textContaining('+40 XP'), findsOneWidget);
  });
}

class HomeCloud extends CloudService {
  bool joined = false;
  bool lessonFinished = false;
  int leagueReads = 0;
  final List<String> requests = [];
  HomeCloud() {
    profile = {
      'name': 'Ada',
      'streak': 0,
      'xp': 0,
      'gems': 0,
      'theme': 'default',
      'completed': <String>[],
      'days': <String, int>{},
      'dailyGoal': 10,
      'inventory': <String>['robot', 'ocean'],
      'sound': false
    };
  }
  @override
  String get accountEmail => 'ada@example.com';
  @override
  String? get accountId => 'me';
  @override
  bool get emailVerified => true;
  @override
  Future<void> update(Map<String, dynamic> patch) async {
    profile!.addAll(patch);
    notifyListeners();
  }

  final course = <String, dynamic>{
    'id': 'course',
    'title': 'C++ adventure',
    'units': [
      {
        'id': 'u',
        'title': 'First steps',
        'description': 'Start here',
        'lessons': [
          {
            'id': 'l',
            'title': 'First lesson',
            'description': 'Variables',
            'intro': 'Read a value',
            'example': 'int n=2;',
            'concepts': ['variables'],
            'questions': []
          }
        ]
      }
    ]
  };
  @override
  Future<void> refresh() async {}
  @override
  Future<dynamic> call(String path,
      {String method = 'GET', Map<String, dynamic>? data}) async {
    requests.add(path);
    return switch (path.split('?').first) {
      '/review' => {'available': 5, 'due': 3, 'count': 0},
      '/classic' => course,
      '/classes' => joined
          ? [
              {'id': 'class1', 'title': 'University C++'}
            ]
          : [],
      '/classes/join' => () {
          joined = true;
          return {'id': 'class1', 'campaignId': 'week1'};
        }(),
      '/classes/class1/campaigns' => [
          {'id': 'week1', 'title': 'Week 1'},
          if (profile!['role'] == 'instructor')
            {'id': 'week2', 'title': 'Week 2'}
        ],
      '/classes/class1/campaigns/week1/standings' => {
          'members': [
            {'name': 'Ada', 'done': 0, 'self': true, 'rank': 1}
          ],
          'total': 1
        },
      '/classes/class1/campaigns/week1' => {'content': course, 'version': 1},
      '/sessions' => {
          'id': 'lesson-session',
          'total': 1,
          'question': {
            'id': 'q',
            'type': 'choice',
            'prompt': 'What is n?',
            'code': 'int n=2;',
            'options': ['1', '2'],
            'hint': 'Read the initializer.'
          }
        },
      '/sessions/lesson-session/answer' => () {
          lessonFinished = true;
          profile!['xp'] = 40;
          profile!['completed'] = ['classic:l'];
          return {
            'correct': true,
            'explanation': 'The value is two.',
            'correctAnswer': 1,
            'finished': true,
            'index': 1,
            'score': 1,
            'total': 1,
            'xpEarned': 40,
            'gemsEarned': 10
          };
        }(),
      '/league' => () {
          leagueReads++;
          return {
            'week': '2026-12-07',
            'members': lessonFinished
                ? [
                    {'uid': 'me', 'name': 'Ada', 'xp': 40, 'rank': 1}
                  ]
                : <dynamic>[]
          };
        }(),
      _ => throw Exception('Unexpected request $path')
    };
  }
}
