import 'package:flutter/material.dart';

class OrderEditor extends StatefulWidget {
  const OrderEditor(
      {super.key,
      required this.lines,
      required this.order,
      required this.locked,
      required this.change});
  final List<String> lines;
  final List<int> order;
  final bool locked;
  final ValueChanged<List<int>> change;
  @override
  State<OrderEditor> createState() => _OrderEditorState();
}

class _OrderEditorState extends State<OrderEditor> {
  final history = <List<int>>[];
  void move(int from, int to) {
    if (widget.locked || from == to) return;
    final copy = List<int>.of(widget.order);
    history.add(List.of(copy));
    final v = copy.removeAt(from);
    copy.insert(to, v);
    widget.change(copy);
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xff6541b8);
    final locked = widget.locked;
    return Column(children: [
      if (!locked)
        Row(children: [
          const Expanded(
              child: Text('Drag a line or tap the arrows.',
                  style: TextStyle(fontWeight: FontWeight.w700))),
          TextButton.icon(
              onPressed: history.isEmpty
                  ? null
                  : () => widget.change(history.removeLast()),
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('Undo'))
        ]),
      ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .62),
          child: ReorderableList(
              primary: false,
              shrinkWrap: true,
              itemCount: widget.order.length,
              onReorderItem: move,
              proxyDecorator: (child, index, animation) => Material(
                  color: Colors.transparent,
                  child: ScaleTransition(
                      scale: Tween(begin: 1.0, end: 1.025).animate(animation),
                      child: child)),
              itemBuilder: (context, i) {
                final id = widget.order[i];
                return Container(
                    key: ValueKey(id),
                    margin:
                        const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
                    decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                            color: const Color(0xff302947), width: 1.7),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0xff302947), offset: Offset(0, 2))
                        ]),
                    child: Row(children: [
                      Expanded(
                          child: ReorderableDragStartListener(
                              index: i,
                              enabled: !locked,
                              child: Container(
                                  constraints:
                                      const BoxConstraints(minHeight: 64),
                                  color: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 8),
                                  child: Row(children: [
                                    Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('${i + 1}',
                                              style: const TextStyle(
                                                  color: purple,
                                                  fontWeight: FontWeight.w900)),
                                          if (!locked)
                                            const Icon(
                                                Icons.drag_indicator_rounded,
                                                color: purple,
                                                size: 21)
                                        ]),
                                    const SizedBox(width: 8),
                                    Expanded(
                                        child: Text(widget.lines[id],
                                            style: const TextStyle(
                                                fontFamily: 'JetBrains Mono',
                                                fontSize: 13,
                                                height: 1.5,
                                                color: Color(0xff242442))))
                                  ])))),
                      if (!locked)
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          for (final d in [-1, 1])
                            IconButton(
                                tooltip:
                                    'Move line ${i + 1} ${d < 0 ? "up" : "down"}',
                                constraints: const BoxConstraints.tightFor(
                                    width: 44, height: 44),
                                visualDensity: VisualDensity.compact,
                                color: purple,
                                onPressed:
                                    i + d < 0 || i + d >= widget.order.length
                                        ? null
                                        : () => move(i, i + d),
                                icon: Icon(d < 0
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded))
                        ])
                    ]));
              }))
    ]);
  }
}
