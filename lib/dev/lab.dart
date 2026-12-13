import 'dart:convert';
import '../services/app_state.dart';

/// Only imported by the developer entry point. All writes are in memory.
class Lab {
  final String bundled;
  late AppState state;
  late String courseJson;
  int days = 0;
  final events = <String>[];
  final checkpoints = <String,
      ({
    String course,
    String save,
    int days,
    LessonResult? result,
    String? warning
  })>{};
  Lab(this.bundled) {
    loadCourse(bundled);
  }

  DateTime now() {
    final t = DateTime.now();
    return DateTime(t.year, t.month, t.day + days, t.hour, t.minute, t.second);
  }

  void log(String message) {
    events.insert(0, '${now().toIso8601String().substring(0, 19)}  $message');
    if (events.length > 100) events.removeLast();
  }

  AppState _parse(String raw) {
    final c = Curriculum.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    if (c.units.isEmpty ||
        c.units.any((u) => u.lessons.isEmpty) ||
        c.lessons.any((l) => l.questions.isEmpty)) {
      throw const FormatException('Empty unit or lesson');
    }
    return AppState.inMemory(c, now: now);
  }

  void loadCourse(String raw) {
    final next = _parse(raw);
    next.finishOnboarding('Ada', 10);
    state = next;
    days = 0;
    courseJson = raw;
    log('Loaded ${state.lessons.length} lessons');
  }

  void save(String slot) {
    checkpoints[slot] = (
      course: courseJson,
      save: state.exportBackup(),
      days: days,
      result: state.lastResult,
      warning: state.storageError
    );
    log('Saved $slot');
  }

  void restore(String slot) {
    final point = checkpoints[slot]!;
    final next = _parse(point.course);
    if (!next.importBackup(point.save))
      throw const FormatException('Invalid snapshot');
    state = next;
    state.lastResult = point.result;
    state.storageError = point.warning;
    courseJson = point.course;
    days = point.days;
    log('Restored $slot');
  }

  void progress(int count) {
    state.resetProgress();
    state.finishOnboarding('Ada', 10);
    for (final l in state.lessons.take(count)) {
      state.completedLessonIds.add(l.id);
      for (final q in l.questions) {
        state.firstAttempts[q.id] = true;
      }
    }
    state.xp = 40 * state.completedLessonIds.length;
    state.retrySave();
  }

  void activity(int streak, int today) {
    state.clearActivity();
    final t = now();
    for (int i = 0; i < streak + (today == 0 ? 1 : 0); i++) {
      final date = DateTime(t.year, t.month, t.day - i)
          .toIso8601String()
          .substring(0, 10);
      state.questionCounts[date] = i == 0 ? today : state.dailyGoal;
    }
    if (streak == 0 && today > 0)
      state.questionCounts[t.toIso8601String().substring(0, 10)] = today;
    state.retrySave();
  }

  void seedMistakes(int count) {
    final ids = state.curriculum!.questionById.keys.take(count);
    state.mistakes
      ..clear()
      ..addAll(ids);
    for (final id in ids) {
      state.firstAttempts[id] = false;
    }
    state.retrySave();
  }

  void grade(bool correct) {
    final q = state.currentQuestion!;
    if (state.session!.checked)
      throw StateError('Advance before grading again');
    if (q.isTyped) {
      state.typeAnswer(correct ? q.solution : 'wrong-answer');
    } else if (q.isBlocks) {
      state.setBlocks(
          correct ? q.correctOrder : q.correctOrder.reversed.toList());
    } else if (q.isOrder) {
      final order = List<int>.of(q.correctOrder);
      if (!correct) {
        final first = order.removeAt(0);
        order.add(first);
      }
      state.setOrder(order);
    } else {
      state.selectChoice(
          correct ? q.answer! : (q.answer! + 1) % q.options.length);
    }
    if (!state.checkAnswer() || state.isCorrect != correct)
      throw StateError('Unexpected grade for ${q.id}');
    log('${q.id} · ${correct ? "correct" : "missed"}');
  }

  void jump(Lesson lesson, int index) {
    final position = state.lessons.indexWhere((l) => l.id == lesson.id);
    if (position < 0 || index < 0 || index >= lesson.questions.length)
      throw RangeError('Unknown target');
    state.abandonSession();
    state.completedLessonIds
        .addAll(state.lessons.take(position).map((l) => l.id));
    if (!state.startLesson(lesson))
      throw StateError('Cannot open ${lesson.id}');
    for (var i = 0; i < index; i++) {
      grade(true);
      state.nextQuestion();
    }
    log('Opened ${lesson.id} · question ${index + 1}');
  }

  void finish({required bool correct}) {
    while (state.session != null) {
      if (!state.session!.checked) grade(correct);
      state.nextQuestion();
    }
  }

  List<String> audit() {
    final issues = <String>[];
    for (final q in state.curriculum!.questionById.values) {
      if (q.options.map((s) => s.trim()).toSet().length != q.options.length)
        issues.add('${q.id} · repeated option');
      if (q.type == 'blank' && !(q.code ?? '').contains('___'))
        issues.add('${q.id} · check blank marker');
      if (q.type == 'output' && q.code == null)
        issues.add('${q.id} · missing code');
      if (q.isTyped) {
        if (!q.grade(null, [], typed: q.solution) || q.grade(null, []))
          issues.add('${q.id} · typed key');
      } else if (q.isOrder || q.isBlocks) {
        if (!q.grade(null, q.correctOrder))
          issues.add('${q.id} · rejected key');
        for (int i = 1; i < q.correctOrder.length; i++) {
          final order = List<int>.of(q.correctOrder);
          order.insert(i - 1, order.removeAt(i));
          if (q.grade(null, order)) issues.add('${q.id} · accepted swap');
        }
      } else {
        for (int i = 0; i < q.options.length; i++) {
          if (q.grade(i, []) != (q.answer == i))
            issues.add('${q.id} · choice $i');
        }
      }
    }
    return issues;
  }
}
