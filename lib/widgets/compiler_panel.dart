import 'package:flutter/material.dart';

class CompilerPanel extends StatelessWidget {
  const CompilerPanel(
      {super.key,
      required this.slots,
      required this.child,
      this.undo,
      this.locked = false});
  final List<int> slots;
  final Widget child;
  final VoidCallback? undo;
  final bool locked;
  @override
  Widget build(BuildContext context) {
    final count = slots.where((v) => v >= 0).length;
    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            color: const Color(0xff252441),
            borderRadius: BorderRadius.circular(20)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
              color: const Color(0xff39365b),
              padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
              child: Row(children: [
                const Icon(Icons.terminal_rounded,
                    color: Color(0xffbca6ff), size: 23),
                const SizedBox(width: 9),
                const Expanded(
                    child: Text('main.cpp',
                        style: TextStyle(
                            fontFamily: 'JetBrains Mono',
                            fontSize: 14,
                            color: Colors.white,
                            fontWeight: FontWeight.w700))),
                if (!locked)
                  IconButton(
                      tooltip: 'Undo',
                      onPressed: undo,
                      disabledColor: Colors.white38,
                      color: Colors.white,
                      icon: const Icon(Icons.undo_rounded)),
              ])),
          Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 6), child: child),
          Padding(
              padding: const EdgeInsets.fromLTRB(15, 6, 15, 14),
              child: Row(children: [
                Expanded(
                    child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                            value: count / slots.length,
                            backgroundColor: Colors.white12,
                            color: count == slots.length
                                ? const Color(0xff69e2bb)
                                : const Color(0xffbcabff)))),
                const SizedBox(width: 12),
                Text('$count/${slots.length}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w700))
              ]))
        ]));
  }
}
