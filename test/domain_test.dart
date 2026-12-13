import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:playtocode/services/app_state.dart';

Map<String, dynamic> fixture() => {
      'schemaVersion': 1,
      'id': 'course',
      'title': 'Python',
      'units': [
        {
          'id': 'u',
          'title': 'Unit',
          'description': 'Description',
          'lessons': [
            for (var i = 0; i < 2; i++)
              {
                'id': 'l$i',
                'title': 'Lesson $i',
                'description': 'Description',
                'concepts': ['Print'],
                'intro': 'Learn print',
                'example': 'print(1)',
                'questions': [
                  {
                    'id': 'q$i',
                    'type': 'choice',
                    'prompt': 'One?',
                    'options': ['1', '2'],
                    'answer': 0,
                    'hint': 'Choose one',
                    'explanation': 'One is 1',
                  },
                ],
              },
          ],
        },
      ],
    };
Future<AppState> create({DateTime Function()? now}) async {
  final a = AppState(now: now);
  await a.load(curriculum: Curriculum.fromJson(fixture()));
  return a;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('parses flat lessons and rejects bad answers and duplicate IDs', () {
    expect(Curriculum.fromJson(fixture()).lessons.length, 2);
    final bad = fixture();
    bad['units'][0]['lessons'][0]['questions'][0]['answer'] = 8;
    expect(() => Curriculum.fromJson(bad), throwsFormatException);
    final duplicate = fixture();
    duplicate['units'][0]['lessons'][1]['questions'][0]['id'] = 'q0';
    expect(() => Curriculum.fromJson(duplicate), throwsFormatException);
  });
  test(
    'cannot skip or double check, unlocks sequentially, rewards once',
    () async {
      final a = await create();
      expect(a.isUnlocked(a.lessons[1]), isFalse);
      expect(a.startLesson(a.lessons[1]), isFalse);
      a.startLesson(a.lessons[0]);
      expect(a.nextQuestion(), isNull);
      expect(a.checkAnswer(), isFalse);
      a.selectChoice(0);
      expect(a.checkAnswer(), isTrue);
      expect(a.checkAnswer(), isFalse);
      expect(a.todayCount, 1);
      expect(a.nextQuestion()!.xpEarned, 40);
      expect(a.isUnlocked(a.lessons[1]), isTrue);
      a.startLesson(a.lessons[0]);
      a.selectChoice(0);
      a.checkAnswer();
      expect(a.nextQuestion()!.xpEarned, 0);
      expect(a.xp, 40);
      await a.flush();
    },
  );
  test(
    'selection and checked feedback survive reload without recounting',
    () async {
      final a = await create();
      a.startLesson(a.lessons[0]);
      a.selectChoice(1);
      await a.flush();
      final b = await create();
      expect(b.session!.selectedIndex, 1);
      expect(b.session!.checked, isFalse);
      b.checkAnswer();
      await b.flush();
      final c = await create();
      expect(c.session!.checked, isTrue);
      expect(c.session!.isCorrect, isFalse);
      expect(c.todayCount, 1);
      expect(c.checkAnswer(), isFalse);
      expect(c.mistakes, contains('q0'));
    },
  );
  test(
    'review clears corrected mistakes, preserves first attempt and grants no XP',
    () async {
      final a = await create();
      a.startLesson(a.lessons[0]);
      a.selectChoice(1);
      a.checkAnswer();
      expect(a.nextQuestion(), isNull);
      expect(a.session!.retrying, isTrue);
      a.selectChoice(1);
      a.checkAnswer();
      expect(a.nextQuestion()!.correct, 0);
      expect(a.startReview(), isTrue);
      a.selectChoice(0);
      a.checkAnswer();
      expect(a.mistakes, isEmpty);
      expect(a.firstAttempts['q0'], isFalse);
      expect(a.nextQuestion()!.xpEarned, 0);
      await a.flush();
    },
  );
  test('order grades exact permutations and rejects malformed content', () {
    final q = Question.fromJson({
      'id': 'o',
      'type': 'order',
      'prompt': 'Sort',
      'options': ['b', 'a'],
      'correctOrder': [1, 0],
      'hint': 'a first',
      'explanation': 'Alphabetical',
    });
    expect(q.grade(null, [1, 0]), isTrue);
    expect(q.grade(null, [0, 1]), isFalse);
    expect(q.grade(null, [1]), isFalse);
    expect(
      () => Question.fromJson({
        'id': 'o',
        'type': 'order',
        'prompt': 'Sort',
        'options': ['b', 'a'],
        'correctOrder': [0, 0],
        'hint': 'a first',
        'explanation': 'Alphabetical',
      }),
      throwsFormatException,
    );
  });
  test(
    'streak crosses year, yesterday remains active, a gap breaks it',
    () async {
      var now = DateTime(2026, 12, 30, 12);
      final a = await create(now: () => now);
      for (var i = 0; i < 3; i++) {
        a.startLesson(a.lessons[0]);
        a.selectChoice(0);
        a.checkAnswer();
        a.nextQuestion();
        now = now.add(const Duration(days: 1));
      }
      expect(a.streak, 3);
      now = now.add(const Duration(days: 1));
      expect(a.streak, 0);
      await a.flush();
    },
  );
  test(
    'malformed backup rejected atomically and valid backup round trips',
    () async {
      final a = await create();
      a.finishOnboarding('Ada', 5);
      await a.flush();
      final backup = a.exportBackup();
      expect(a.importBackup('{"schemaVersion":1}'), isFalse);
      expect(a.name, 'Ada');
      expect(a.importBackup(backup), isTrue);
      await a.flush();
    },
  );
  test('active practice cannot be overwritten by lesson or review', () async {
    final a = await create();
    a.startLesson(a.lessons[0]);
    a.selectChoice(1);
    a.checkAnswer();
    expect(a.startLesson(a.lessons[0]), isFalse);
    expect(a.startReview(), isFalse);
    expect(a.session!.selectedIndex, 1);
    expect(a.session!.checked, isTrue);
    a.abandonSession();
    expect(a.startReview(), isTrue);
    await a.flush();
  });
  test('damaged session preserves saved completed progress on load', () async {
    final a = await create();
    a.startLesson(a.lessons[0]);
    a.selectChoice(0);
    a.checkAnswer();
    a.nextQuestion();
    a.startLesson(a.lessons[1]);
    await a.flush();
    final save = a.toJson();
    (save['session'] as Map)['index'] = 99;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppState.storageKey, jsonEncode(save));
    final b = await create();
    expect(b.xp, 40);
    expect(b.completedLessonIds, contains('l0'));
    expect(b.session, isNull);
    expect(b.storageError, isNotNull);
    b.retrySave();
    await b.flush();
    expect(b.storageError, isNull);
    final c = await create();
    expect(c.storageError, isNull);
    expect(c.xp, 40);
  });
}
