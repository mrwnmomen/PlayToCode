import 'package:flutter/material.dart';
import '../services/app_state.dart';
import 'code_example.dart';

class MistakeNotebook extends StatefulWidget {
  const MistakeNotebook({super.key, required this.state});
  final AppState state;
  @override
  State<MistakeNotebook> createState() => _NotebookState();
}

class _NotebookState extends State<MistakeNotebook> {
  late bool corrected;
  @override
  void initState() {
    super.initState();
    corrected = widget.state.mistakes.isEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final rows = [
      for (final lesson in state.lessons)
        for (final q in lesson.questions)
          if (state.mistakeHistory.contains(q.id) &&
              state.mistakes.contains(q.id) != corrected)
            (title: lesson.title, q: q)
    ];
    const accent = Color(0xff6745b5);
    return Scaffold(
        appBar: AppBar(title: const Text('Mistake notebook')),
        body: SafeArea(
            child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 32),
                itemCount: rows.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0)
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(spacing: 8, runSpacing: 6, children: [
                                for (final done in [false, true])
                                  ChoiceChip(
                                      label: Text(
                                          done ? 'Corrected' : 'To revisit'),
                                      selected: corrected == done,
                                      onSelected: (_) =>
                                          setState(() => corrected = done))
                              ]),
                              const SizedBox(height: 14),
                              Text(rows.isEmpty
                                  ? (corrected
                                      ? 'Questions you correct will appear here.'
                                      : 'You’ve corrected every question in your notebook.')
                                  : 'Try recalling the answer before opening the explanation.'),
                            ]));
                  final row = rows[i - 1];
                  final q = row.q;
                  return Card(
                      key: ValueKey(q.id),
                      margin: const EdgeInsets.only(bottom: 16),
                      color: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(
                              color: Color(0xff242442), width: 1.5)),
                      child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(row.title,
                                    style: const TextStyle(
                                        color: accent,
                                        fontWeight: FontWeight.w800)),
                                const SizedBox(height: 8),
                                Text(q.prompt,
                                    style: const TextStyle(
                                        fontFamily: 'Lilita',
                                        fontSize: 21,
                                        height: 1.2)),
                                if (q.code?.isNotEmpty == true) ...[
                                  const SizedBox(height: 12),
                                  CodeExample(q.code!)
                                ],
                                ExpansionTile(
                                    tilePadding: EdgeInsets.zero,
                                    childrenPadding:
                                        const EdgeInsets.only(bottom: 16),
                                    expandedCrossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    title: const Text('Answer and explanation'),
                                    children: [
                                      CodeExample(q.solution),
                                      const SizedBox(height: 10),
                                      Text(q.explanation)
                                    ]),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                    onPressed: () =>
                                        Navigator.pop(context, q.id),
                                    icon: const Icon(Icons.replay_rounded),
                                    label: const Text('Try this question'))
                              ])));
                })));
  }
}
