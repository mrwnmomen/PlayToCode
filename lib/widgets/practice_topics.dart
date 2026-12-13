import 'package:flutter/material.dart';
import '../services/app_state.dart';

class PracticeTopics extends StatelessWidget {
  const PracticeTopics(
      {super.key,
      required this.state,
      required this.onPractice,
      required this.onCheckpoint});
  final AppState state;
  final ValueChanged<String> onPractice, onCheckpoint;

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xff6541b8);
    const ink = Color(0xff242442);
    final topics = state.curriculum!.units.indexed
        .map((entry) {
          final (index, unit) = entry;
          final questions = unit.lessons.expand((l) => l.questions);
          final missed =
              questions.where((q) => state.mistakes.contains(q.id)).length;
          final due = questions.where((q) => state.dueForReview(q.id)).length;
          final done = unit.lessons
              .where((l) => state.completedLessonIds.contains(l.id))
              .length;
          return (
            unit: unit,
            index: index,
            missed: missed,
            due: due,
            done: done
          );
        })
        .where((t) =>
            t.done + t.missed + t.due > 0 ||
            t.unit.lessons
                .expand((l) => l.questions)
                .any((q) => state.hasSchedule(q.id)))
        .toList()
      ..sort((a, b) {
        if (a.missed != b.missed) return b.missed.compareTo(a.missed);
        if (a.due != b.due) return b.due.compareTo(a.due);
        return a.index.compareTo(b.index);
      });
    return Column(children: [
      for (final t in topics)
        Builder(builder: (context) {
          final best = state.checkpointBest(t.unit.id);
          final ready = state.checkpointReady(t.unit);
          final status = [
            if (t.missed > 0) '${t.missed} missed',
            if (t.due > 0) '${t.due} due',
            if (t.missed + t.due == 0) 'Mixed practice'
          ].join(' · ');
          return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: ink, width: 1.5)),
              padding: const EdgeInsets.all(16),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                        'UNIT ${t.index + 1}   ·   ${t.done}/${t.unit.lessons.length} LESSONS',
                        style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            color: purple,
                            letterSpacing: .5)),
                    const SizedBox(height: 6),
                    Text(t.unit.title,
                        style: const TextStyle(
                            fontFamily: 'Lilita', fontSize: 21, color: ink)),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xffefe9ff),
                            foregroundColor: purple,
                            minimumSize: const Size(0, 50)),
                        onPressed: () => onPractice(t.unit.id),
                        icon: const Icon(Icons.replay_rounded),
                        label: Text(status)),
                    if (ready) ...[
                      const SizedBox(height: 10),
                      FilledButton.icon(
                          key: ValueKey('checkpoint-${t.unit.id}'),
                          style: FilledButton.styleFrom(
                              backgroundColor: ink,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 54)),
                          icon: Icon(
                              best == 5
                                  ? Icons.emoji_events_rounded
                                  : Icons.flag_rounded,
                              color: const Color(0xffffd449)),
                          label: Text(
                              best == null
                                  ? 'Checkpoint · 5 questions'
                                  : 'Checkpoint · Best $best/5',
                              textAlign: TextAlign.center),
                          onPressed: () => onCheckpoint(t.unit.id))
                    ] else if (t.unit.lessons
                            .expand((l) => l.questions)
                            .length >=
                        5) ...[
                      const SizedBox(height: 12),
                      const Text('Complete this unit to unlock its checkpoint.',
                          textAlign: TextAlign.center)
                    ]
                  ]));
        })
    ]);
  }
}
