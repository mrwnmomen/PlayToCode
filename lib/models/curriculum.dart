class Curriculum {
  final String id, title;
  final List<Unit> units;
  Curriculum({required this.id, required this.title, required this.units});
  List<Lesson> get lessons => units.expand((u) => u.lessons).toList();
  Map<String, Question> get questionById => {
        for (final l in lessons)
          for (final q in l.questions) q.id: q,
      };
  factory Curriculum.fromJson(Map<String, dynamic> json) {
    if (json['schemaVersion'] != 1) {
      throw const FormatException('Unsupported curriculum schemaVersion');
    }
    final curriculum = Curriculum(
      id: _text(json, 'id'),
      title: _text(json, 'title'),
      units: _maps(json, 'units').map(Unit.fromJson).toList(),
    );
    final ids = <String>{};
    for (final id in [
      curriculum.id,
      ...curriculum.units.map((u) => u.id),
      ...curriculum.lessons.map((l) => l.id),
      ...curriculum.questionById.keys,
    ]) {
      if (!ids.add(id)) throw FormatException('Duplicate curriculum ID: $id');
    }
    final questions = curriculum.lessons.expand((l) => l.questions).toList();
    if (questions.length != curriculum.questionById.length) {
      throw const FormatException('Duplicate question ID');
    }
    return curriculum;
  }
}

class Unit {
  final String id, title, description;
  final List<Lesson> lessons;
  Unit({
    required this.id,
    required this.title,
    required this.description,
    required this.lessons,
  });
  factory Unit.fromJson(Map<String, dynamic> j) => Unit(
        id: _text(j, 'id'),
        title: _text(j, 'title'),
        description: _text(j, 'description'),
        lessons: _maps(j, 'lessons').map(Lesson.fromJson).toList(),
      );
}

class CodeStep {
  final int line;
  final String note, state;
  const CodeStep(this.line, this.note, this.state);
  static List<CodeStep> read(Map<String, dynamic> lesson) {
    if (lesson['walkthrough'] == null) return const [];
    final lines = (lesson['example'] as String).split('\n');
    final items = _maps(lesson, 'walkthrough');
    if (items.length > 60) throw const FormatException('Use up to 60 steps');
    return items.map((item) {
      final line = item['line'];
      if (line is! int ||
          line < 1 ||
          line > lines.length ||
          lines[line - 1].trim().isEmpty) {
        throw const FormatException(
            'Walkthrough refers to an invalid code line');
      }
      return CodeStep(line, _text(item, 'note'), _text(item, 'state'));
    }).toList(growable: false);
  }
}

class Lesson {
  final String id, title, description, intro, example;
  final List<CodeStep> walkthrough;
  final List<String> concepts;
  final List<Question> questions;
  Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.intro,
    this.walkthrough = const [],
    required this.example,
    required this.concepts,
    required this.questions,
  });
  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: _text(j, 'id'),
        title: _text(j, 'title'),
        description: _text(j, 'description'),
        intro: _text(j, 'intro'),
        example: _text(j, 'example'),
        walkthrough: CodeStep.read(j),
        concepts: _strings(j, 'concepts', nonempty: false),
        questions: _maps(j, 'questions').map(Question.fromJson).toList(),
      );
}

class Question {
  final String id, type, prompt, hint, explanation;
  final String? code;
  final List<String> options, optionFeedback;
  final int? answer;
  final List<int> correctOrder;
  Question({
    required this.id,
    required this.type,
    required this.prompt,
    this.code,
    required this.options,
    this.optionFeedback = const [],
    this.answer,
    this.correctOrder = const [],
    required this.hint,
    required this.explanation,
  });
  bool get isOrder => type == 'order';
  bool get isTyped => type == 'typed';
  bool get isBlocks => type == 'blocks';
  String get solution {
    if (isBlocks) {
      var i = 0;
      return code!.replaceAllMapped('___', (_) => options[correctOrder[i++]]);
    }
    return isOrder
        ? correctOrder.map((n) => options[n]).join('\n')
        : options[answer!];
  }

  bool validBlocks(List<int> slots) {
    final placed = slots.where((v) => v != -1);
    return slots.length == correctOrder.length &&
        placed.toSet().length == placed.length &&
        placed.every((v) => v >= 0 && v < options.length);
  }

  bool grade(int? selection, List<int> order, {String typed = ''}) => isTyped
      ? typed.trim() == options[answer!]
      : (isOrder || isBlocks)
          ? order.length == correctOrder.length &&
              List.generate(
                order.length,
                (i) => order[i] == correctOrder[i],
              ).every((v) => v)
          : selection == answer;
  String feedbackFor(int? selection, List<int> order) {
    if (isBlocks && order.length == correctOrder.length) {
      for (var i = 0; i < order.length; i++) {
        if (order[i] != correctOrder[i])
          return 'Look again at block ${i + 1}. $explanation';
      }
    }
    if (isOrder && order.length == correctOrder.length) {
      for (var i = 0; i < order.length; i++) {
        if (order[i] != correctOrder[i]) {
          return 'Check line ${i + 1}. It should start with “${options[correctOrder[i]]}”. $explanation';
        }
      }
    }
    if (selection != null &&
        selection >= 0 &&
        selection < optionFeedback.length) {
      return optionFeedback[selection];
    }
    return explanation;
  }

  factory Question.fromJson(Map<String, dynamic> j) {
    final type = _text(j, 'type');
    if (!['choice', 'output', 'blank', 'order', 'typed', 'blocks']
        .contains(type)) {
      throw FormatException('Unknown question type: $type');
    }
    final options = _strings(j, 'options');
    if (type == 'typed' &&
        (options.length != 1 ||
            j['code'] is! String ||
            '___'.allMatches(j['code']).length != 1))
      throw const FormatException('Typed questions need one blank and one key');
    if (type != 'typed' && options.length < 2) {
      throw const FormatException('A question needs at least two options');
    }
    int? answer;
    var order = <int>[];
    if (type == 'order' || type == 'blocks') {
      final raw = j['correctOrder'];
      if (raw is! List || raw.any((v) => v is! int)) {
        throw const FormatException('Invalid correctOrder');
      }
      order = raw.cast<int>();
      if ((type == 'order' && order.length != options.length) ||
          (type == 'blocks' &&
              (order.length < 2 ||
                  j['code'] is! String ||
                  '___'.allMatches(j['code']).length != order.length ||
                  options.toSet().length != options.length)) ||
          order.toSet().length != order.length ||
          order.any((v) => v < 0 || v >= options.length)) {
        throw const FormatException(
          'correctOrder must be a permutation of options',
        );
      }
    } else {
      if (j['answer'] is! int ||
          j['answer'] < 0 ||
          j['answer'] >= options.length) {
        throw const FormatException('Answer index is out of range');
      }
      answer = j['answer'] as int;
    }
    if (j['code'] != null && j['code'] is! String) {
      throw const FormatException('Invalid code');
    }
    final feedback = j['optionFeedback'] == null
        ? <String>[]
        : _strings(j, 'optionFeedback');
    if (feedback.isNotEmpty && feedback.length != options.length) {
      throw const FormatException('Feedback must match options');
    }
    return Question(
      optionFeedback: feedback,
      id: _text(j, 'id'),
      type: type,
      prompt: _text(j, 'prompt'),
      code: j['code'] as String?,
      options: options,
      answer: answer,
      correctOrder: order,
      hint: _text(j, 'hint'),
      explanation: _text(j, 'explanation'),
    );
  }
}

String _text(Map<String, dynamic> j, String key) {
  final value = j[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing or invalid $key');
  }
  return value;
}

List<Map<String, dynamic>> _maps(Map<String, dynamic> j, String key) {
  final value = j[key];
  if (value is! List ||
      value.isEmpty ||
      value.any((v) => v is! Map<String, dynamic>)) {
    throw FormatException('Missing or invalid $key');
  }
  return value.cast<Map<String, dynamic>>();
}

List<String> _strings(
  Map<String, dynamic> j,
  String key, {
  bool nonempty = true,
}) {
  final value = j[key];
  if (value is! List ||
      (nonempty && value.isEmpty) ||
      value.any((v) => v is! String || v.trim().isEmpty)) {
    throw FormatException('Missing or invalid $key');
  }
  return value.cast<String>();
}
