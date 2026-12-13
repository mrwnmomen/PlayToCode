import 'package:flutter/material.dart';

/// Keep the task prominent even with a long prompt or large system text.
class QuestionHeading extends StatelessWidget {
  const QuestionHeading(
      {super.key, required this.prompt, required this.type, this.level});

  final String prompt, type;
  final String? level;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (type) {
      'typed' => (Icons.keyboard_rounded, 'Type the answer'),
      'blocks' => (Icons.extension_rounded, 'Build with blocks'),
      'blank' => (Icons.code_rounded, 'Fill the blank'),
      'order' => (Icons.swap_vert_rounded, 'Order the code'),
      'output' => (Icons.terminal_rounded, 'Predict the output'),
      _ => (Icons.checklist_rounded, 'Choose one answer'),
    };
    const purple = Color(0xff6541b8);
    return LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 310;
      final size = prompt.length > 70
          ? (compact ? 26.0 : 29.0)
          : (compact ? 30.0 : 34.0);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 20, color: purple),
          const SizedBox(width: 7),
          Expanded(
              child: Text(
                  [if (level != null) level!, label]
                      .join('  ·  ')
                      .toUpperCase(),
                  style: const TextStyle(
                      fontFamily: 'Baloo',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .45,
                      height: 1.25,
                      color: purple))),
        ]),
        const SizedBox(height: 12),
        Semantics(
            header: true,
            child: Text(prompt,
                style: TextStyle(
                    fontFamily: 'Lilita',
                    fontSize: size,
                    height: 1.12,
                    color: const Color(0xff242442)))),
      ]);
    });
  }
}
