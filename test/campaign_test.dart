import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:playtocode/services/app_state.dart';

Curriculum readCampaign() => Curriculum.fromJson(
      jsonDecode(File('assets/content/classic.json').readAsStringSync())
          as Map<String, dynamic>,
    );
Future<AppState> loadCampaign() async {
  final state = AppState(now: () => DateTime(2026, 10, 14, 12));
  await state.load(curriculum: readCampaign());
  return state;
}

void answerCorrectly(AppState state) {
  final question = state.currentQuestion!;
  if (question.isTyped) {
    state.typeAnswer(question.solution);
  } else if (question.isBlocks) {
    state.setBlocks(question.correctOrder);
  } else if (question.isOrder) {
    state.setOrder(question.correctOrder);
  } else {
    state.selectChoice(question.answer!);
  }
  expect(state.checkAnswer(), isTrue, reason: question.id);
  expect(state.isCorrect, isTrue, reason: question.id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
      'all unit checkpoints cover three lessons, resume and preserve scores without XP',
      () {
    final course = readCampaign();
    final state = AppState.inMemory(course);
    for (final unit in course.units) {
      expect(state.startCheckpoint(unit.id), isFalse);
      state.completedLessonIds.addAll(unit.lessons.map((l) => l.id));
      final missed = unit.lessons.first.questions.first.id;
      state.mistakes.add(missed);
      expect(state.startCheckpoint(unit.id), isTrue);
      expect(state.startCheckpoint(unit.id), isFalse);
      final ids = state.session!.questionIds;
      expect(ids, contains(missed));
      expect(ids.toSet(), hasLength(5));
      for (final lesson in unit.lessons) {
        expect(lesson.questions.any((q) => ids.contains(q.id)), isTrue);
      }
      answerCorrectly(state);
      state.nextQuestion();
      final backup = state.exportBackup();
      state.abandonSession();
      expect(state.importBackup(backup), isTrue);
      expect(state.session!.index, 1);
      expect(state.session!.questionIds, ids);
      while (state.session != null) {
        answerCorrectly(state);
        state.nextQuestion();
      }
      expect(state.lastResult!.checkpointId, unit.id);
      expect(state.checkpointBest(unit.id), 5);
      expect(state.xp, 0);
      expect(state.startCheckpoint(unit.id), isTrue);
      while (state.session != null) {
        final q = state.currentQuestion!;
        if (q.isTyped) {
          state.typeAnswer('wrong');
        } else if (q.isBlocks) {
          state.setBlocks(q.correctOrder.reversed.toList());
        } else if (q.isOrder) {
          state.setOrder(q.correctOrder.reversed.toList());
        } else {
          state.selectChoice((q.answer! + 1) % q.options.length);
        }
        state.checkAnswer();
        state.nextQuestion();
      }
      expect(state.lastResult!.correct, 0);
      expect(state.checkpointBest(unit.id), 5);
    }
    final saved = state.exportBackup();
    state.resetProgress();
    expect(state.checkpointBest(course.units.first.id), isNull);
    expect(state.importBackup(saved), isTrue);
    expect(state.checkpointBest(course.units.first.id), 5);
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('all multiple choice exercises explain each of four distinct choices',
      () {
    for (final q in readCampaign()
        .questionById
        .values
        .where((q) => !q.isOrder && !q.isTyped && !q.isBlocks)) {
      expect(q.options.toSet().length, 4, reason: q.id);
      expect(q.optionFeedback.toSet().length, 4, reason: q.id);
      expect(q.feedbackFor(q.answer, []), q.explanation, reason: q.id);
    }
    expect(
        () => Question.fromJson({
              'id': 'test',
              'type': 'choice',
              'prompt': 'Which?',
              'options': ['a', 'b'],
              'answer': 0,
              'hint': 'Hint',
              'explanation': 'Why',
              'optionFeedback': ['one']
            }),
        throwsFormatException);
  });

  test('review dates survive backups, early practice, reset and old saves', () {
    var day = DateTime(2026, 12, 31, 23, 50);
    final course = readCampaign();
    final s = AppState.inMemory(course, now: () => day);
    void finish() {
      while (s.session != null) {
        answerCorrectly(s);
        s.nextQuestion();
      }
    }

    s.startLesson(s.lessons.first);
    finish();
    expect(s.dueCount, 0);
    expect(s.startReview(unitId: course.units.last.id), isFalse);
    expect(s.startReview(unitId: course.units.first.id), isTrue);
    finish();
    final snapshot = s.exportBackup();
    s.resetProgress();
    expect(s.canReview, isFalse);
    expect(s.importBackup(snapshot), isTrue);
    day = DateTime(2027, 1, 1);
    expect(s.dueCount, 5);
    s.startReview();
    finish();
    day = DateTime(2027, 1, 3);
    expect(s.dueCount, 0);
    day = DateTime(2027, 1, 4);
    expect(s.dueCount, 5);
    expect(s.xp, 40);
    expect(
        s.importBackup(jsonEncode({
          ...s.toJson(),
          'reviewStrength': {s.lessons.first.questions.first.id: 99}
        })),
        isFalse);
    expect(s.dueCount, 5);
    final legacy = s.toJson()
      ..remove('reviewDue')
      ..remove('reviewStrength');
    expect(s.importBackup(jsonEncode(legacy)), isTrue);
    expect(s.dueCount, 0);
    expect(s.startReview(), isTrue);
  });

  test('real campaign contains 17 units, 51 lessons and 278 unique exercises',
      () {
    final campaign = readCampaign();
    expect(campaign.units.length, 17);
    expect(campaign.lessons.length, 51);
    expect(campaign.questionById.length, 278);
    expect(campaign.units.every((unit) => unit.lessons.length == 3), isTrue);
    expect(campaign.lessons.every((lesson) => lesson.questions.length >= 5),
        isTrue);
    expect(campaign.questionById.values.map((q) => q.type).toSet(),
        {'choice', 'output', 'blank', 'order', 'typed', 'blocks'});
  });

  test(
      'every actual exercise accepts its key and rejects every wrong choice or swapped order',
      () {
    for (final question in readCampaign().questionById.values) {
      if (question.isTyped) {
        expect(question.grade(null, [], typed: question.solution), isTrue);
        expect(question.grade(null, [], typed: 'wrong'), isFalse);
      } else if (question.isOrder || question.isBlocks) {
        expect(question.grade(null, question.correctOrder), isTrue,
            reason: question.id);
        for (var i = 0; i < question.correctOrder.length - 1; i++) {
          final wrong = List<int>.of(question.correctOrder);
          final temp = wrong[i];
          wrong[i] = wrong[i + 1];
          wrong[i + 1] = temp;
          expect(question.grade(null, wrong), isFalse,
              reason: '${question.id}, swap $i');
        }
        expect(question.grade(null, question.correctOrder.skip(1).toList()),
            isFalse,
            reason: question.id);
      } else {
        for (var choice = 0; choice < question.options.length; choice++) {
          expect(question.grade(choice, []), choice == question.answer,
              reason: '${question.id}, choice $choice');
        }
        expect(question.grade(null, []), isFalse, reason: question.id);
      }
    }
  });

  test(
      'complete real campaign in order, restore all progress and replay without additional XP',
      () async {
    var state = await loadCampaign();
    state.finishOnboarding('Ada', 15);
    for (var i = 0; i < state.lessons.length; i++) {
      final lesson = state.lessons[i];
      expect(state.isUnlocked(lesson), isTrue, reason: lesson.id);
      if (i + 1 < state.lessons.length) {
        expect(state.isUnlocked(state.lessons[i + 1]), isFalse);
      }
      expect(state.startLesson(lesson), isTrue);
      for (var q = 0; q < lesson.questions.length; q++) {
        answerCorrectly(state);
        final result = state.nextQuestion();
        if (q < lesson.questions.length - 1) {
          expect(result, isNull);
        } else {
          expect(result!.correct, lesson.questions.length);
          expect(result.total, lesson.questions.length);
          expect(result.accuracy, 1);
          expect(result.xpEarned, 40);
          expect(result.review, isFalse);
        }
      }
      expect(state.xp, (i + 1) * 40);
      // Restore between units to exercise durable sequencing and unlock state.
      if ((i + 1) % 3 == 0) {
        await state.flush();
        state = await loadCampaign();
      }
    }
    expect(state.xp, 2040);
    expect(state.completedLessonIds.length, 51);
    expect(state.progress, 1);
    expect(state.firstAttempts.length, 278);
    expect(state.accuracy, 1);
    expect(state.todayCount, 278);
    expect(state.mistakes, isEmpty);
    expect(state.name, 'Ada');
    expect(state.dailyGoal, 15);
    expect(state.onboarded, isTrue);
    expect(state.session, isNull);
    expect(state.lessons.every(state.isUnlocked), isTrue);
    expect(state.startLesson(state.lessons.first), isTrue);
    LessonResult? replay;
    while (state.session != null) {
      answerCorrectly(state);
      replay = state.nextQuestion();
    }
    expect(replay!.xpEarned, 0);
    expect(state.xp, 2040);
    await state.flush();
    final restored = await loadCampaign();
    expect(restored.xp, 2040);
    expect(restored.completedLessonIds.length, 51);
  });

  test(
      'real mistake survives reload, review corrects it and does not rewrite first attempt',
      () async {
    var state = await loadCampaign();
    state.startLesson(state.lessons.first);
    final question = state.currentQuestion!;
    state.selectChoice((question.answer! + 1) % question.options.length);
    state.checkAnswer();
    expect(state.isCorrect, isFalse);
    state.nextQuestion();
    while (!state.session!.retrying) {
      answerCorrectly(state);
      state.nextQuestion();
    }
    await state.flush();
    state = await loadCampaign();
    expect(state.session!.retrying, isTrue);
    expect(state.currentQuestion!.id, question.id);
    state.selectChoice((question.answer! + 1) % question.options.length);
    state.checkAnswer();
    expect(state.nextQuestion()!.correct, 4);
    await state.flush();
    state = await loadCampaign();
    expect(state.mistakes, {question.id});
    expect(state.firstAttempts[question.id], isFalse);
    expect(state.startReview(), isTrue);
    expect(state.session!.questionIds, [question.id]);
    answerCorrectly(state);
    final result = state.nextQuestion()!;
    expect(result.review, isTrue);
    expect(result.xpEarned, 0);
    expect(state.mistakes, isEmpty);
    expect(state.firstAttempts[question.id], isFalse);
    expect(state.xp, 40);
    await state.flush();
    state = await loadCampaign();
    expect(state.mistakes, isEmpty);
  });

  test(
      'source line breaks and C++ escaped newline example retain distinct meanings',
      () {
    final questions = readCampaign().questionById;
    expect(questions['u1-l1-q3']!.code, contains('\nstd::cout'));
    expect(questions['u1-l2-q3']!.code, 'std::cout << "A\\nB";');
    expect(
        questions['u1-l2-q3']!.options[questions['u1-l2-q3']!.answer!], 'A\nB');
  });
}
