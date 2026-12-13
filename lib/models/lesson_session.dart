class LessonSession {
  final List<String> questionIds;
  final String? lessonId, checkpointId;
  final DateTime startedAt;
  int index;
  int? selectedIndex;
  String typed;
  List<int> order;
  bool checked;
  final Map<String, bool> answers;
  final Map<String, bool>? originalAnswers;
  bool get retrying => originalAnswers != null;
  bool get needsRetry => !review && !retrying && answers.containsValue(false);
  LessonSession({
    required this.questionIds,
    this.lessonId,
    this.originalAnswers,
    this.checkpointId,
    DateTime? startedAt,
    this.index = 0,
    this.selectedIndex,
    this.typed = '',
    this.order = const [],
    this.checked = false,
    Map<String, bool>? answers,
  })  : startedAt = startedAt ?? DateTime.now(),
        answers = answers ?? {};
  bool get review => lessonId == null;
  int get correctCount => answers.values.where((v) => v).length;
  bool get isCorrect => answers[questionIds[index]] == true;
  Map<String, dynamic> toJson() => {
        'questionIds': questionIds,
        'lessonId': lessonId,
        if (checkpointId != null) 'checkpointId': checkpointId,
        'startedAt': startedAt.toIso8601String(),
        'index': index,
        'selectedIndex': selectedIndex,
        if (typed.isNotEmpty) 'typed': typed,
        'order': order,
        'checked': checked,
        'answers': answers,
        if (retrying) 'originalAnswers': originalAnswers,
      };
  factory LessonSession.fromJson(Map<String, dynamic> j) => LessonSession(
        questionIds: (j['questionIds'] as List).cast<String>(),
        lessonId: j['lessonId'] as String?,
        checkpointId: j['checkpointId'] as String?,
        startedAt: DateTime.parse(j['startedAt'] as String),
        index: j['index'] as int,
        selectedIndex: j['selectedIndex'] as int?,
        typed: j['typed'] as String? ?? '',
        order: (j['order'] as List).cast<int>(),
        checked: j['checked'] as bool,
        originalAnswers: j['originalAnswers'] == null
            ? null
            : Map<String, bool>.from(j['originalAnswers'] as Map),
        answers: Map<String, bool>.from(j['answers'] as Map),
      );
}

class LessonResult {
  final int correct, total, xpEarned, seconds;
  final bool review;
  final String? checkpointId, lessonId;
  const LessonResult({
    required this.correct,
    required this.total,
    required this.xpEarned,
    required this.seconds,
    required this.review,
    this.lessonId,
    this.checkpointId,
  });
  double get accuracy => total == 0 ? 0 : correct / total;
}

class Achievement {
  final String id, title, description;
  final bool unlocked;
  const Achievement(this.id, this.title, this.description, this.unlocked);
}
