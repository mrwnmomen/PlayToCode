import 'package:playtocode/widgets/streak_flame.dart';
import 'current_lesson_jump.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../services/app_state.dart';

const _ink = Color(0xff242442);
const _orange = Color(0xffff6638);
const _mint = Color(0xff32c7ac);
const _locked = Color(0xffd8d2c7);

/// Six stepping stones per bay follow the real curriculum unlock order.
class CampaignIslands extends StatelessWidget {
  const CampaignIslands({
    super.key,
    this.weekly = false,
    required this.state,
    required this.onLesson,
  });

  final bool weekly;
  final AppState state;
  final ValueChanged<Lesson> onLesson;

  @override
  Widget build(BuildContext context) {
    final lessons = state.lessons;
    final available = lessons.where((lesson) =>
        state.isUnlocked(lesson) &&
        !state.completedLessonIds.contains(lesson.id));
    final currentId = available.isEmpty ? null : available.first.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var start = 0; start < lessons.length; start += 6)
          _CampaignBay(
            weekly: weekly,
            lessons:
                lessons.sublist(start, (start + 6).clamp(0, lessons.length)),
            number: start ~/ 6 + 1,
            firstUnit: state.curriculum!.units.indexWhere(
                    (u) => u.lessons.any((l) => l.id == lessons[start].id)) +
                1,
            lastUnit: state.curriculum!.units.indexWhere((u) => u.lessons.any(
                    (l) =>
                        l.id ==
                        lessons[(start + 5).clamp(0, lessons.length - 1)].id)) +
                1,
            currentId: currentId,
            state: state,
            onLesson: onLesson,
          ),
      ],
    );
  }
}

class _CampaignBay extends StatelessWidget {
  final bool weekly;
  const _CampaignBay({
    required this.weekly,
    required this.lessons,
    required this.number,
    required this.firstUnit,
    required this.lastUnit,
    required this.currentId,
    required this.state,
    required this.onLesson,
  });

  final List<Lesson> lessons;
  final int number, firstUnit, lastUnit;
  final String? currentId;
  final AppState state;
  final ValueChanged<Lesson> onLesson;

  @override
  Widget build(BuildContext context) {
    const positions = IslandTrail.positions;
    final count = lessons.length;
    final mascot = IslandTrail.mascotPosition(count);
    final height = math.max(positions[count - 1].dy + 86, mascot.dy + 110);

    final done = lessons
        .where((lesson) => state.completedLessonIds.contains(lesson.id))
        .length;
    final title = state.curriculum!.units
        .sublist(firstUnit - 1, lastUnit)
        .map((u) => u.title)
        .join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 66),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
          decoration: BoxDecoration(
            color: weekly ? const Color(0xff64d9c4) : _orange,
            border: Border.all(color: _ink, width: 2),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        weekly
                            ? 'CLASS PRACTICE · BAY $number'
                            : firstUnit == lastUnit
                                ? 'BAY $number · UNIT $firstUnit'
                                : 'BAY $number · UNITS $firstUnit–$lastUnit',
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                            letterSpacing: .8)),
                    const SizedBox(height: 6),
                    Text(title,
                        style: const TextStyle(
                            fontFamily: 'Lilita',
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: _ink)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.flag_rounded, color: _ink, size: 34),
            ],
          ),
        ),
        const SizedBox(height: 32),
        AspectRatio(
          aspectRatio: 342 / height,
          child: FittedBox(
            fit: BoxFit.contain,
            child: SizedBox(
              width: 342,
              height: height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                      child: CustomPaint(
                          painter: IslandTrail(count,
                              seed: IslandTrail.seedFor(
                                  lessons.first.id, number)))),
                  Positioned(
                      left: 16,
                      top: 137,
                      width: 94,
                      child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text('$done of ${lessons.length}\ncomplete',
                              style: const TextStyle(
                                  fontFamily: 'Lilita',
                                  fontSize: 13,
                                  height: 1.2,
                                  color: _ink)))),
                  Positioned(
                      left: mascot.dx,
                      top: mascot.dy,
                      child: ExcludeSemantics(
                          child: SvgPicture.asset('assets/art/map_think.svg',
                              width: 102, height: 102))),
                  for (var i = 0; i < lessons.length; i++)
                    Positioned(
                      left: positions[i].dx,
                      top: positions[i].dy,
                      child: lessons[i].id == currentId
                          ? CurrentLessonAnchor(child: _island(i))
                          : _island(i),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 48),
      ],
    );
  }

  Widget _island(int i) => _Island(
        weekly: weekly,
        lesson: lessons[i],
        number: (number - 1) * 6 + i + 1,
        completed: state.completedLessonIds.contains(lessons[i].id),
        unlocked: state.isUnlocked(lessons[i]),
        current: lessons[i].id == currentId,
        onTap: () => onLesson(lessons[i]),
      );
}

/// Island top-left positions and connector dots share one 342-unit canvas.
/// Reserve space outside both rounded borders before spacing the circles.
class IslandTrail extends CustomPainter {
  const IslandTrail(this.count, {this.seed = 0})
      : assert(count >= 1 && count <= 6);

  final int count, seed;
  // A stable seed keeps the route fixed during rebuilds and across launches.
  static int seedFor(String firstLesson, int bay) =>
      firstLesson.codeUnits.fold<int>(
          bay, (value, character) => (value * 31 + character) & 0x7fffffff);

  static const positions = [
    Offset(14, 18),
    Offset(140, 64),
    Offset(266, 134),
    Offset(140, 219),
    Offset(14, 287),
    Offset(140, 363),
  ];
  static const side = 62.0;
  static const radius = 4.5;
  static const _margin = side / 2 + radius + 6;
  static Offset mascotPosition(int count) => switch (count) {
        1 || 2 => const Offset(229, 70),
        3 => const Offset(112, 149),
        _ => const Offset(232, 295),
      };

  Iterable<Offset> segment(int index) sync* {
    assert(index >= 0 && index + 1 < count);
    const center = Offset(side / 2, side / 2);
    final random = math.Random(seed + index * 7919);
    double range(double low, double high) =>
        low + random.nextDouble() * (high - low);
    final from = positions[index] + center;
    final to = positions[index + 1] + center;
    final sign = (to.dx - from.dx).sign;
    final end = to + Offset(-sign * _margin, range(-3, 7));
    final path = Path();
    // At turns leave from below the island. Between turns the open
    // corridor is at the side, away from the next row's play badge.
    if (index.isEven) {
      final first = index == 0;
      final start = from +
          Offset(sign * (first ? range(9, 17) : range(-10, 9)), _margin + 5);
      final span = end - start;
      final control = start +
          Offset(span.dx * (first ? range(.32, .51) : range(.15, .35)),
              first ? range(28, 40) : span.dy + range(14, 25));
      path.moveTo(start.dx, start.dy);
      path.quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    } else {
      final start = from + Offset(sign * _margin, range(-5, 7));
      // Constrain the handles so the S bend can't double back on itself.
      final lead = range(26, 33);
      final tail = range(26, 33);
      path.moveTo(start.dx, start.dy);
      path.cubicTo(start.dx + sign * lead, start.dy + range(4, 10),
          end.dx - sign * tail, end.dy - range(4, 10), end.dx, end.dy);
    }
    // Equal distances along the arc keep dots evenly spaced through bends.
    final arc = path.computeMetrics().first;
    final gaps = (arc.length / 16).round().clamp(3, 8);
    for (var i = 0; i <= gaps; i++) {
      yield arc.getTangentForOffset(arc.length * i / gaps)!.position;
    }
  }

  Iterable<Offset> get dots sync* {
    for (int i = 0; i < count - 1; i++) {
      yield* segment(i);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = _locked;
    for (final point in dots) {
      canvas.drawCircle(point, radius, paint);
    }
  }

  @override
  bool shouldRepaint(IslandTrail oldDelegate) =>
      oldDelegate.count != count || oldDelegate.seed != seed;
}

class _Island extends StatelessWidget {
  final bool weekly;
  const _Island({
    required this.weekly,
    required this.lesson,
    required this.number,
    required this.completed,
    required this.unlocked,
    required this.current,
    required this.onTap,
  });

  final Lesson lesson;
  final int number;
  final bool completed, unlocked, current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = completed
        ? 'Completed. Replay lesson'
        : unlocked
            ? 'Available lesson'
            : 'Locked lesson';
    return Tooltip(
      message: unlocked
          ? lesson.title
          : '${lesson.title}. Complete the previous lesson to unlock.',
      child: Semantics(
        button: true,
        enabled: unlocked,
        label: '${lesson.title}. $status',
        child: SizedBox(
          width: IslandTrail.side,
          height: IslandTrail.side,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: completed
                      ? (weekly ? const Color(0xffffd449) : _mint)
                      : unlocked
                          ? (weekly ? const Color(0xff64d9c4) : _orange)
                          : _locked,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: _ink, width: 2),
                  boxShadow: const [
                    BoxShadow(color: _ink, offset: Offset(0, 4)),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: ValueKey('lesson_${lesson.id}'),
                    onTap: unlocked ? onTap : null,
                    borderRadius: BorderRadius.circular(24),
                    child: Center(
                      child: unlocked && !completed
                          ? Text('$number',
                              style: const TextStyle(
                                  fontFamily: 'Lilita',
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: _ink))
                          : Icon(
                              completed
                                  ? Icons.check_rounded
                                  : Icons.lock_outline_rounded,
                              color: _ink,
                              size: 34),
                    ),
                  ),
                ),
              ),
              if (current)
                Positioned(
                  left: -12,
                  right: -12,
                  top: -30,
                  height: 24,
                  child: IgnorePointer(
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        color: _ink,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: _ink, width: 1.5),
                      ),
                      child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('PLAY NOW',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white))),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget statPill(String name, String label, Color color) => Tooltip(
    message: '$name · $label',
    child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
            color: Color.alphaBlend(color.withValues(alpha: .12), Colors.white),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _ink, width: 1.6),
            boxShadow: const [BoxShadow(color: _ink, offset: Offset(0, 2))]),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (name == 'Streak')
            StreakFlame(int.tryParse(label) ?? 0, size: 36)
          else
            SvgPicture.asset('assets/art/$name.svg', width: 32, height: 32),
          const SizedBox(width: 3),
          Flexible(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label,
                      style: const TextStyle(
                          fontFamily: 'Lilita', fontSize: 21, color: _ink))))
        ])));
Future<Lesson?> showSyllabus(BuildContext context, AppState state,
    {Map<String, int> questionCounts = const {}}) {
  return showModalBottomSheet<Lesson>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: const Color(0xfffff8ec),
    showDragHandle: true,
    builder: (_) => _Syllabus(state: state, questionCounts: questionCounts),
  );
}

class _Syllabus extends StatefulWidget {
  const _Syllabus({required this.state, required this.questionCounts});
  final Map<String, int> questionCounts;
  final AppState state;
  @override
  State<_Syllabus> createState() => _SyllabusState();
}

class _SyllabusState extends State<_Syllabus> {
  final search = TextEditingController();
  String query = '';
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final course = state.curriculum!;
    final levels = {for (final (i, l) in state.lessons.indexed) l.id: i + 1};
    final next = state.lessons
            .where((l) => l.id == state.session?.lessonId)
            .firstOrNull ??
        state.nextLesson;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final matches = <int, List<Lesson>>{};
    for (final (index, unit) in course.units.indexed) {
      final lessons = unit.lessons
          .where((lesson) => [
                unit.title,
                'Unit ${index + 1}',
                'Level ${levels[lesson.id]}',
                'Bay ${(levels[lesson.id]! - 1) ~/ 6 + 1}',
                lesson.title,
                lesson.description,
                ...lesson.concepts
              ].join(' ').toLowerCase().contains(query))
          .toList();
      if (lessons.isNotEmpty) matches[index] = lessons;
    }
    Widget tile(Lesson lesson) {
      final unlocked = state.isUnlocked(lesson);
      final done = state.completedLessonIds.contains(lesson.id);
      final total = widget.questionCounts[lesson.id] ?? lesson.questions.length;
      final progress = state.session?.lessonId == lesson.id
          ? 'Resume'
          : done
              ? 'Complete · Play again'
              : unlocked
                  ? 'Ready to start'
                  : 'Locked';
      final detail = [
        if (total > 0) '$total ${total == 1 ? "question" : "questions"}',
        progress
      ].join(' · ');
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        enabled: unlocked,
        leading: Icon(
            done
                ? Icons.check_circle_rounded
                : unlocked
                    ? Icons.play_circle_fill_rounded
                    : Icons.lock_rounded,
            color: done
                ? const Color(0xff14705e)
                : unlocked
                    ? const Color(0xff6745b5)
                    : null,
            size: 30),
        title: Text('Level ${levels[lesson.id]} · ${lesson.title}',
            style: const TextStyle(fontWeight: FontWeight.w800)),
        isThreeLine: true,
        subtitle: Text('${lesson.description}\n$detail'),
        onTap: unlocked ? () => Navigator.pop(context, lesson) : null,
      );
    }

    return FractionallySizedBox(
      heightFactor: .92,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, keyboard),
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            if (keyboard == 0) ...[
              Text(course.title,
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: search,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search lessons and topics',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          search.clear();
                          setState(() => query = '');
                        }),
                filled: true,
                fillColor: Colors.white,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
            const SizedBox(height: 14),
            if (next != null && query.isEmpty)
              FilledButton.icon(
                  icon: const Icon(Icons.play_arrow_rounded),
                  onPressed: () => Navigator.pop(context, next),
                  label: Text('Continue · ${next.title}')),
            if (matches.isEmpty)
              const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                      'No lessons found. Try a topic like loops or input.')),
            for (final entry in matches.entries)
              Builder(
                  key: ValueKey('${entry.key}-${query.isEmpty}'),
                  builder: (_) {
                    final unit = course.units[entry.key];
                    final done = unit.lessons
                        .where((l) => state.completedLessonIds.contains(l.id))
                        .length;
                    final bay = (levels[unit.lessons.first.id]! - 1) ~/ 6 + 1;
                    final title = Text(
                        course.units.length == 1
                            ? '1. ${unit.title}'
                            : 'Bay $bay · Unit ${entry.key + 1}\n${unit.title}',
                        style: const TextStyle(
                            fontFamily: 'Lilita', fontSize: 20));
                    if (query.isNotEmpty)
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 14),
                            title,
                            ...entry.value.map(tile),
                            const Divider()
                          ]);
                    return ExpansionTile(
                      key: PageStorageKey('unit-${unit.id}'),
                      initiallyExpanded: unit.lessons.contains(next),
                      tilePadding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 4),
                      title: title,
                      subtitle: Text(
                          '$done of ${unit.lessons.length} lessons complete'),
                      children: [
                        Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 6),
                            child: Text(unit.description)),
                        ...entry.value.map(tile),
                      ],
                    );
                  }),
          ],
        ),
      ),
    );
  }
}
