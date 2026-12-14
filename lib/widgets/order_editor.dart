import 'compiler_panel.dart';
import 'package:flutter/material.dart';

class OrderEditor extends StatefulWidget {
  const OrderEditor(
      {super.key,
      this.tray = false,
      required this.lines,
      required this.order,
      required this.locked,
      required this.change});
  final bool tray;
  final List<String> lines;
  final List<int> order;
  final bool locked;
  final ValueChanged<List<int>> change;
  @override
  State<OrderEditor> createState() => _OrderEditorState();
}

class _OrderEditorState extends State<OrderEditor> {
  final history = <List<int>>[];
  int? selected;
  void update(List<int> next) {
    if (widget.locked) return;
    history.add(List.of(widget.order));
    setState(() => selected = null);
    widget.change(next);
  }

  void place(int id, int to) {
    final next = List.of(widget.order);
    final from = next.indexOf(id);
    if (id >= 0 && from >= 0) {
      if (from == to) return;
      next.removeAt(from);
      next.insert(to, id);
    } else {
      next[to] = id;
    }
    update(next);
  }

  Widget tile(int id, {int? row}) {
    final locked = widget.locked;
    final face = Material(
        color: row == null ? const Color(0xffe9dfff) : const Color(0xfff8f6ff),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: locked || row != null
                ? null
                : () => place(id, selected ?? widget.order.indexOf(-1)),
            child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 54),
                child: Row(children: [
                  if (!locked)
                    const Icon(Icons.drag_indicator_rounded,
                        color: Color(0xff7151b4), size: 20),
                  Expanded(
                      child: Padding(
                          padding: const EdgeInsets.all(7),
                          child: Text(widget.lines[id],
                              style: const TextStyle(
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 13,
                                  height: 1.45,
                                  color: Color(0xff242442),
                                  fontWeight: FontWeight.w700)))),
                  if (!locked && row == null)
                    const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child:
                            Icon(Icons.add_rounded, color: Color(0xff6541b8))),
                  if (!locked && row != null) ...[
                    if (widget.tray)
                      IconButton(
                          tooltip: 'Remove line ${row + 1}',
                          constraints: const BoxConstraints.tightFor(
                              width: 36, height: 44),
                          padding: EdgeInsets.zero,
                          onPressed: () => place(-1, row),
                          icon: const Icon(Icons.close_rounded, size: 18)),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      for (final d in [-1, 1])
                        IconButton(
                            tooltip:
                                'Move line ${row + 1} ${d < 0 ? "up" : "down"}',
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints.tightFor(
                                width: 40, height: 36),
                            onPressed:
                                row + d < 0 || row + d >= widget.order.length
                                    ? null
                                    : () => place(id, row + d),
                            icon: Icon(d < 0
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded))
                    ])
                  ]
                ]))));
    if (locked) return face;
    return LayoutBuilder(
        builder: (context, box) => LongPressDraggable<int>(
            delay: const Duration(milliseconds: 160),
            data: id,
            feedback: SizedBox(width: box.maxWidth, child: face),
            childWhenDragging: Opacity(opacity: .3, child: face),
            child: face));
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final active = selected ?? order.indexOf(-1);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!widget.locked)
        Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(active < 0
                ? 'Hold and drag a line or use the arrows to reorder.'
                : 'Tap a block to insert it, or hold and drag it to a line.')),
      CompilerPanel(
          slots: order,
          locked: widget.locked,
          undo: history.isEmpty
              ? null
              : () {
                  setState(() => selected = null);
                  widget.change(history.removeLast());
                },
          child: Column(children: [
            for (final (i, id) in order.indexed)
              Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    SizedBox(
                        width: 26,
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                fontFamily: 'JetBrains Mono',
                                fontSize: 12,
                                color: Color(0xffbdb8dc)))),
                    Expanded(
                        child: DragTarget<int>(
                            onWillAcceptWithDetails: (d) =>
                                !widget.locked && d.data != id,
                            onAcceptWithDetails: (d) => place(d.data, i),
                            builder: (context, hover, _) => AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
                                decoration: BoxDecoration(
                                    color: i == active
                                        ? const Color(0xff443c71)
                                        : Colors.white.withValues(alpha: .06),
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                        width: 2,
                                        color: hover.isNotEmpty
                                            ? const Color(0xff69e2bb)
                                            : i == active
                                                ? const Color(0xffbda4ff)
                                                : Colors.transparent)),
                                child: id >= 0
                                    ? tile(id, row: i)
                                    : TextButton(
                                        onPressed: widget.locked
                                            ? null
                                            : () =>
                                                setState(() => selected = i),
                                        style: TextButton.styleFrom(
                                            foregroundColor: Colors.white,
                                            minimumSize: const Size(0, 52)),
                                        child: Text(i == active
                                            ? '+ Add line'
                                            : 'Select line')))))
                  ]))
          ])),
      if (active >= 0 && !widget.locked) ...[
        const SizedBox(height: 18),
        const Text('Code blocks',
            style: TextStyle(fontFamily: 'Lilita', fontSize: 20)),
        for (final id in widget.lines.asMap().keys)
          if (!order.contains(id))
            Padding(padding: const EdgeInsets.only(top: 10), child: tile(id))
      ]
    ]);
  }
}
