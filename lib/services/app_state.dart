import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/curriculum.dart';
import '../models/lesson_session.dart';
export '../models/curriculum.dart';
export '../models/lesson_session.dart';

class AppState extends ChangeNotifier {
  static const storageKey = 'playToCode.state.v1';
  final DateTime Function() now;
  final bool _inMemory;
  AppState({DateTime Function()? now})
      : _inMemory = false,
        now = now ?? DateTime.now;

  /// A transient session that never opens or writes the device save.
  AppState.inMemory(Curriculum course, {DateTime Function()? now})
      : _inMemory = true,
        now = now ?? DateTime.now,
        curriculum = course;
  Curriculum? curriculum;
  SharedPreferences? _preferences;
  String name = '';
  int dailyGoal = 10;
  bool onboarded = false, sound = true;
  int xp = 0;
  final Set<String> completedLessonIds = {}, mistakes = {};
  final Set<String> mistakeHistory = {};
  final Map<String, int> questionCounts = {};
  final Map<String, bool> firstAttempts = {};
  // Calendar dates keep practice intervals stable across daylight saving changes.
  static const _intervals = [1, 3, 7, 14, 30];
  final Map<String, String> _due = {};
  final Map<String, int> _strength = {};
  Lesson? get nextLesson => lessons
      .where((l) => !completedLessonIds.contains(l.id) && isUnlocked(l))
      .firstOrNull;
  final _best = <String, int>{};
  int? checkpointBest(String id) => _best[id];
  bool hasSchedule(String id) => _due.containsKey(id);
  bool dueForReview(String id) =>
      _due.containsKey(id) &&
      _due[id]!.compareTo(_date(now())) <= 0 &&
      !mistakes.contains(id);
  int get dueCount => _due.entries
      .where((e) =>
          e.value.compareTo(_date(now())) <= 0 && !mistakes.contains(e.key))
      .length;
  LessonSession? session;
  LessonResult? lastResult;
  String? storageError;
  Future<void> _pending = Future.value();
  List<Lesson> get lessons => curriculum?.lessons ?? [];
  Question? get currentQuestion => session == null
      ? null
      : curriculum?.questionById[session!.questionIds[session!.index]];
  bool get isCorrect => session?.isCorrect ?? false;
  double get progress =>
      lessons.isEmpty ? 0 : completedLessonIds.length / lessons.length;
  String? _goalReachedDay;
  bool claimGoalCelebration() {
    if (_goalReachedDay != _date(now())) return false;
    _goalReachedDay = null;
    _changed();
    return true;
  }

  String? _celebratedDay;
  bool claimLessonCelebration() {
    final day = _date(now());
    if (_celebratedDay == day) return false;
    _celebratedDay = day;
    _changed();
    return true;
  }

  void clearActivity() {
    questionCounts.clear();
    _celebratedDay = null;
    _goalReachedDay = null;
  }

  bool get temporary => _inMemory;
  int countOn(DateTime day) => questionCounts[_date(day)] ?? 0;
  int get todayCount => questionCounts[_date(now())] ?? 0;
  double get accuracy => firstAttempts.isEmpty
      ? 0
      : firstAttempts.values.where((v) => v).length / firstAttempts.length;
  bool get canReview =>
      mistakes.isNotEmpty || completedLessonIds.isNotEmpty || _due.isNotEmpty;
  int get streak {
    var day = DateTime(now().year, now().month, now().day);
    if ((questionCounts[_date(day)] ?? 0) == 0) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while ((questionCounts[_date(day)] ?? 0) > 0) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  List<Achievement> get achievements => [
        for (final threshold in [1, 3, 6, 18])
          Achievement(
            'lessons_$threshold',
            '$threshold ${threshold == 1 ? 'lesson' : 'lessons'} complete',
            'Complete $threshold lessons',
            completedLessonIds.length >= threshold,
          ),
        Achievement(
          'streak_3',
          'Three-day streak',
          'Practice on three consecutive days',
          streak >= 3,
        ),
        Achievement(
          'goal',
          'Daily goal',
          'Reach your daily question goal',
          todayCount >= dailyGoal,
        ),
      ];
  bool isUnlocked(Lesson lesson) {
    final i = lessons.indexWhere((l) => l.id == lesson.id);
    return i >= 0 &&
        (i == 0 ||
            completedLessonIds.contains(lesson.id) ||
            completedLessonIds.contains(lessons[i - 1].id));
  }

  Future<void> load({
    Curriculum? curriculum,
    SharedPreferences? preferences,
  }) async {
    if (_inMemory)
      throw StateError("Transient sessions cannot load device data");
    this.curriculum = curriculum ??
        Curriculum.fromJson(
          jsonDecode(await rootBundle.loadString('assets/content/classic.json'))
              as Map<String, dynamic>,
        );
    try {
      _preferences = preferences ?? await SharedPreferences.getInstance();
      final raw = _preferences!.getString(storageKey);
      if (raw != null) {
        _restore(jsonDecode(raw) as Map<String, dynamic>, recoverSession: true);
      }
    } catch (_) {
      storageError =
          'Saved progress could not be loaded. You can keep learning on this device.';
    }
    notifyListeners();
  }

  void _restore(Map<String, dynamic> j, {bool recoverSession = false}) {
    if (j['schemaVersion'] != 1) {
      throw const FormatException('Invalid save version');
    }
    // Parse into locals before replacing live state, so malformed saves cannot half-apply.
    final savedName = j['name'] as String;
    final goal = j['dailyGoal'] as int;
    final savedXp = j['xp'] as int;
    final onboarding = j['onboarded'] as bool;
    final savedSound = j['sound'] as bool;
    final completed = (j['completedLessonIds'] as List)
        .cast<String>()
        .where((id) => lessons.any((l) => l.id == id))
        .toSet();
    final savedMistakes = (j['mistakes'] as List)
        .cast<String>()
        .where((id) => curriculum!.questionById.containsKey(id))
        .toSet();
    final due = Map<String, String>.from(j['reviewDue'] as Map? ?? {});
    final strength = Map<String, int>.from(j['reviewStrength'] as Map? ?? {});
    final known = curriculum!.questionById;
    due.removeWhere((id, _) => !known.containsKey(id));
    strength.removeWhere((id, _) => !known.containsKey(id));
    if (due.values.any((d) => !_validDate(d)) ||
        strength.values.any((n) => n < 0 || n >= _intervals.length)) {
      throw const FormatException('Invalid practice schedule');
    }
    final best = Map<String, int>.from(j['checkpointBest'] as Map? ?? {});
    best.removeWhere(
        (id, _) => !curriculum!.units.any((unit) => unit.id == id));
    if (best.values.any((score) => score < 0 || score > 5))
      throw const FormatException('Invalid checkpoint score');
    final counts = Map<String, int>.from(j['questionCounts'] as Map);
    final attempts = Map<String, bool>.from(j['firstAttempts'] as Map);
    final history = (j['mistakeHistory'] as List? ?? [])
        .cast<String>()
        .where(known.containsKey)
        .toSet()
      ..addAll(savedMistakes)
      ..addAll(attempts.keys
          .where((id) => attempts[id] == false && known.containsKey(id)));
    if (![5, 10, 15].contains(goal) ||
        savedXp < 0 ||
        counts.values.any((v) => v < 0) ||
        counts.keys.any((key) => !_validDate(key))) {
      throw const FormatException('Invalid save values');
    }
    LessonSession? restored;
    if (j['session'] != null) {
      try {
        restored = LessonSession.fromJson(
          Map<String, dynamic>.from(j['session'] as Map),
        );
        _validateSession(restored, completed);
      } catch (_) {
        if (!recoverSession) rethrow;
        restored = null;
        storageError =
            'Your completed progress was recovered, but the unfinished practice was damaged. You can start it again.';
      }
    }
    _due
      ..clear()
      ..addAll(due);
    _strength
      ..clear()
      ..addAll(strength);
    name = savedName;
    dailyGoal = goal;
    xp = savedXp;
    onboarded = onboarding;
    sound = savedSound;
    completedLessonIds
      ..clear()
      ..addAll(completed);
    mistakeHistory
      ..clear()
      ..addAll(history);
    mistakes
      ..clear()
      ..addAll(savedMistakes);
    _goalReachedDay =
        j['goalReachedDay'] is String ? j['goalReachedDay'] as String : null;
    _celebratedDay =
        j['celebratedDay'] is String ? j['celebratedDay'] as String : null;
    questionCounts
      ..clear()
      ..addAll(counts);
    firstAttempts
      ..clear()
      ..addEntries(
        attempts.entries.where(
          (entry) => curriculum!.questionById.containsKey(entry.key),
        ),
      );
    _best
      ..clear()
      ..addAll(best);
    session = restored;
  }

  void _validateSession(LessonSession s, Set<String> completed) {
    final ids = s.questionIds;
    if (ids.isEmpty ||
        ids.toSet().length != ids.length ||
        ids.any((id) => !curriculum!.questionById.containsKey(id)) ||
        s.index < 0 ||
        s.index >= ids.length) {
      throw const FormatException('Invalid session questions');
    }
    if (s.checkpointId != null) {
      final unit =
          curriculum!.units.where((u) => u.id == s.checkpointId).firstOrNull;
      if (unit == null ||
          !s.review ||
          ids.length != 5 ||
          !unit.lessons.every((l) => completed.contains(l.id)) ||
          !unit.lessons
              .expand((l) => l.questions)
              .map((q) => q.id)
              .toSet()
              .containsAll(ids)) {
        throw const FormatException('Invalid checkpoint');
      }
    }
    if (s.retrying && s.review)
      throw const FormatException('Invalid lesson retry');
    if (s.lessonId != null) {
      final lesson = lessons.where((l) => l.id == s.lessonId).firstOrNull;
      if (lesson == null) throw const FormatException('Unknown lesson');
      // Finish a pending five-question session from the previous campaign
      // with its original question IDs. A replay includes new exercises.
      final legacy = (s.originalAnswers?.length ?? ids.length) == 5 &&
          lesson.questions.length > 5 &&
          lesson.questions.skip(5).every((q) => q.isTyped || q.isBlocks);
      final all = lesson.questions
          .take(legacy ? 5 : lesson.questions.length)
          .map((q) => q.id)
          .toList();
      final original = s.originalAnswers;
      if (original != null &&
          (original.length != all.length || !all.every(original.containsKey)))
        throw const FormatException('Invalid original answers');
      final expected = original == null
          ? all
          : all.where((id) => original[id] == false).toList();
      if (!listEquals(expected, ids))
        throw const FormatException('Invalid lesson questions');
    }
    if (s.answers.length != s.index + (s.checked ? 1 : 0) ||
        s.answers.keys.any(
          (id) => !ids.take(s.index + (s.checked ? 1 : 0)).contains(id),
        )) {
      throw const FormatException('Invalid session answers');
    }
    final q = curriculum!.questionById[ids[s.index]]!;
    if (s.selectedIndex != null &&
        (s.selectedIndex! < 0 || s.selectedIndex! >= q.options.length)) {
      throw const FormatException('Invalid selection');
    }
    // v1.0.22 stored empty editor slots as -1. Preserve placed lines
    // and fill only the gaps with the unused options in their original order.
    if (q.isOrder &&
        !s.checked &&
        s.order.contains(-1) &&
        q.validBlocks(s.order)) {
      final unused =
          q.options.asMap().keys.where((id) => !s.order.contains(id)).iterator;
      s.order = [
        for (final id in s.order)
          id != -1 ? id : (unused.moveNext() ? unused.current : -1)
      ];
    }
    if (q.isOrder &&
        (s.order.length != q.options.length ||
            s.order.toSet().length != q.options.length ||
            s.order.any((v) => v < 0 || v >= q.options.length))) {
      throw const FormatException('Invalid order');
    }
    if (s.typed.length > 80 || (q.isBlocks && !q.validBlocks(s.order)))
      throw const FormatException('Invalid draft');
    if (s.checked &&
        ((!ready(q, s)) ||
            q.grade(s.selectedIndex, s.order, typed: s.typed) != s.isCorrect)) {
      throw const FormatException('Invalid grading');
    }
  }

  Map<String, dynamic> toJson() => {
        'schemaVersion': 1,
        'name': name,
        'dailyGoal': dailyGoal,
        'onboarded': onboarded,
        'sound': sound,
        'xp': xp,
        'completedLessonIds': completedLessonIds.toList(),
        'mistakes': mistakes.toList(),
        'mistakeHistory': mistakeHistory.toList(),
        'checkpointBest': _best,
        'reviewDue': _due,
        'reviewStrength': _strength,
        'goalReachedDay': _goalReachedDay,
        'celebratedDay': _celebratedDay,
        'questionCounts': questionCounts,
        'firstAttempts': firstAttempts,
        'session': session?.toJson(),
      };
  String exportBackup() => jsonEncode(toJson());
  bool importBackup(String raw) {
    try {
      _restore(jsonDecode(raw) as Map<String, dynamic>);
      lastResult = null;
      _changed();
      return true;
    } catch (_) {
      return false;
    }
  }

  void _changed() {
    if (_inMemory) {
      storageError = null;
      notifyListeners();
      return;
    }
    final snapshot = jsonEncode(toJson());
    _pending = _pending.then((_) async {
      try {
        _preferences ??= await SharedPreferences.getInstance();
        if (!await _preferences!.setString(storageKey, snapshot)) {
          throw StateError('Storage unavailable');
        }
        if (storageError != null) {
          storageError = null;
          notifyListeners();
        }
      } catch (_) {
        storageError =
            'Progress is available for this session, but could not be saved. Please try again.';
        notifyListeners();
      }
    });
    notifyListeners();
  }

  Future<void> flush() => _pending;
  void retrySave() => _changed();
  void finishOnboarding(String name, int goal) {
    updateProfile(name, goal);
    onboarded = true;
    _changed();
  }

  void updateProfile(String newName, int goal) {
    if (![5, 10, 15].contains(goal)) {
      throw ArgumentError('Daily goal must be 5, 10, or 15');
    }
    name = newName.trim().isEmpty ? 'Learner' : newName.trim();
    dailyGoal = goal;
    _changed();
  }

  void setSound(bool value) {
    sound = value;
    _changed();
  }

  bool startLesson(Lesson lesson) {
    if (session != null || !isUnlocked(lesson)) return false;
    final canonical = lessons.firstWhere((l) => l.id == lesson.id);
    session = LessonSession(
      questionIds: canonical.questions.map((q) => q.id).toList(),
      lessonId: lesson.id,
      startedAt: now(),
    );
    lastResult = null;
    _initializeQuestion();
    _changed();
    return true;
  }

  bool checkpointReady(Unit unit) =>
      unit.lessons.every((l) => completedLessonIds.contains(l.id)) &&
      unit.lessons.expand((l) => l.questions).length >= 5;

  bool startCheckpoint(String id) {
    final unit = curriculum!.units.where((u) => u.id == id).firstOrNull;
    if (session != null || unit == null || !checkpointReady(unit)) return false;
    // Sample across lessons before repeating one. Prefer missed questions,
    // then unseen formats, then scheduled recall over early practice.
    final buckets = unit.lessons
        .map((l) => List<Question>.of(l.questions)..shuffle())
        .toList()
      ..shuffle();
    final types = <String>{};
    final ids = <String>[];
    int priority(Question q) =>
        (mistakes.contains(q.id) ? 4 : 0) +
        (types.contains(q.type) ? 0 : 2) +
        (dueForReview(q.id) ? 1 : 0);
    while (ids.length < 5) {
      for (final bucket in buckets) {
        if (bucket.isEmpty) continue;
        final q = bucket.reduce((a, b) => priority(a) >= priority(b) ? a : b);
        ids.add(q.id);
        types.add(q.type);
        bucket.remove(q);
        if (ids.length == 5) break;
      }
    }
    session =
        LessonSession(questionIds: ids, checkpointId: id, startedAt: now());
    lastResult = null;
    _initializeQuestion();
    _changed();
    return true;
  }

  List<String> practiceIds({String? unitId}) {
    final available = curriculum!.units
        .where((unit) => unitId == null || unit.id == unitId)
        .expand((unit) => unit.lessons)
        .expand((lesson) => lesson.questions.where((q) =>
            completedLessonIds.contains(lesson.id) ||
            mistakes.contains(q.id) ||
            _due.containsKey(q.id)))
        .map((q) => q.id)
        .toList();
    final missed = available.where(mistakes.contains).toList();
    if (missed.isNotEmpty) return missed;
    final today = _date(now());
    final due = available
        .where((id) => (_due[id] ?? today).compareTo(today) <= 0)
        .toList();
    final pool = due.isEmpty ? available : due;
    pool.shuffle();
    pool.sort((a, b) => (_due[a] ?? today).compareTo(_due[b] ?? today));
    return pool;
  }

  bool retryMistake(String id) {
    if (session != null ||
        !mistakeHistory.contains(id) ||
        !curriculum!.questionById.containsKey(id)) return false;
    session = LessonSession(questionIds: [id], startedAt: now());
    lastResult = null;
    _initializeQuestion();
    _changed();
    return true;
  }

  bool startReview({String? unitId}) {
    if (session != null) return false;
    final ids = practiceIds(unitId: unitId);
    if (ids.isEmpty) return false;
    session = LessonSession(
      questionIds: ids.take(10).toList(),
      startedAt: now(),
    );
    lastResult = null;
    _initializeQuestion();
    _changed();
    return true;
  }

  void _initializeQuestion() {
    final s = session!;
    s.selectedIndex = null;
    s.checked = false;
    s.typed = '';
    final q = currentQuestion!;
    s.order = q.isBlocks
        ? List.filled(q.correctOrder.length, -1)
        : List.generate(q.options.length, (i) => i);
  }

  static bool ready(Question q, LessonSession s) => q.isTyped
      ? s.typed.trim().isNotEmpty
      : q.isBlocks
          ? q.validBlocks(s.order) && !s.order.contains(-1)
          : q.isOrder
              ? s.order.isNotEmpty
              : s.selectedIndex != null;

  void typeAnswer(String value) {
    final s = session;
    if (s == null ||
        s.checked ||
        currentQuestion?.isTyped != true ||
        value.length > 80) return;
    s.typed = value;
    _changed();
  }

  void setBlocks(List<int> slots) {
    final s = session;
    final q = currentQuestion;
    if (s == null ||
        s.checked ||
        q == null ||
        !q.isBlocks ||
        !q.validBlocks(slots)) return;
    s.order = List.of(slots);
    _changed();
  }

  void selectChoice(int index) {
    final s = session;
    final q = currentQuestion;
    if (s == null ||
        q == null ||
        s.checked ||
        q.isOrder ||
        q.isBlocks ||
        q.isTyped ||
        index < 0 ||
        index >= q.options.length) {
      return;
    }
    s.selectedIndex = index;
    _changed();
  }

  void setOrder(List<int> order) {
    final s = session;
    final q = currentQuestion;
    if (s == null || q == null || s.checked || !q.isOrder) return;
    if (order.length != q.options.length ||
        order.toSet().length != order.length ||
        order.any((v) => v < 0 || v >= order.length)) {
      return;
    }
    s.order = List.of(order);
    _changed();
  }

  bool checkAnswer() {
    final s = session;
    final q = currentQuestion;
    if (s == null || q == null || s.checked || !ready(q, s)) {
      return false;
    }
    final correct = q.grade(s.selectedIndex, s.order, typed: s.typed);
    s.answers[q.id] = correct;
    s.checked = true;
    firstAttempts.putIfAbsent(q.id, () => correct);
    final time = now();
    if (correct) {
      // Replaying early cannot skip the next scheduled retrieval.
      if ((_due[q.id] ?? '').compareTo(_date(time)) <= 0) {
        final level = ((_strength[q.id] ?? -1) + 1)
            .clamp(0, _intervals.length - 1)
            .toInt();
        _strength[q.id] = level;
        _due[q.id] = _date(
            DateTime.utc(time.year, time.month, time.day + _intervals[level]));
      }
      mistakes.remove(q.id);
    } else {
      _strength.remove(q.id);
      _due.remove(q.id);
      mistakes.add(q.id);
      mistakeHistory.add(q.id);
    }
    final date = _date(now());
    questionCounts[date] = (questionCounts[date] ?? 0) + 1;
    if (questionCounts[date] == dailyGoal) _goalReachedDay = date;
    _changed();
    return true;
  }

  LessonResult? nextQuestion() {
    final s = session;
    if (s == null || !s.checked) return null;
    if (s.index + 1 < s.questionIds.length) {
      s.index++;
      _initializeQuestion();
      _changed();
      return null;
    }
    if (s.needsRetry) {
      session = LessonSession(
          lessonId: s.lessonId,
          startedAt: s.startedAt,
          originalAnswers: Map.of(s.answers),
          questionIds:
              s.questionIds.where((id) => s.answers[id] == false).toList());
      _initializeQuestion();
      _changed();
      return null;
    }
    var earned = 0;
    if (s.lessonId != null && completedLessonIds.add(s.lessonId!)) {
      earned = 40;
      xp += earned;
    }
    final checkpoint = s.checkpointId;
    if (checkpoint != null && s.correctCount > (_best[checkpoint] ?? -1)) {
      _best[checkpoint] = s.correctCount;
    }
    lastResult = LessonResult(
      checkpointId: checkpoint,
      lessonId: s.lessonId,
      correct:
          s.originalAnswers?.values.where((v) => v).length ?? s.correctCount,
      total: s.originalAnswers?.length ?? s.questionIds.length,
      xpEarned: earned,
      seconds: now().difference(s.startedAt).inSeconds.clamp(0, 864000).toInt(),
      review: s.review,
    );
    session = null;
    _changed();
    return lastResult;
  }

  void abandonSession() {
    session = null;
    _changed();
  }

  void resetProgress() {
    completedLessonIds.clear();
    mistakes.clear();
    mistakeHistory.clear();
    _best.clear();
    _due.clear();
    _strength.clear();
    firstAttempts.clear();
    clearActivity();
    xp = 0;
    session = null;
    lastResult = null;
    _changed();
  }

  static bool _validDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final parsed = DateTime.tryParse(value);
    return parsed != null && _date(parsed) == value;
  }

  static String _date(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
