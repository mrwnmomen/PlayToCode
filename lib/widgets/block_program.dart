import 'compiler_panel.dart';
import 'package:flutter/material.dart';
import '../models/curriculum.dart';

const _ink = Color(0xff242442), _purple = Color(0xff6745b5);

class BlockProgram extends StatefulWidget {
  const BlockProgram(
      {super.key,
      required this.question,
      required this.slots,
      required this.locked,
      required this.change});
  final Question question;
  final List<int> slots;
  final bool locked;
  final ValueChanged<List<int>> change;
  @override
  State<BlockProgram> createState() => _BlockProgramState();
}

class _BlockProgramState extends State<BlockProgram> {
  int? selected;
  final history = <List<int>>[];
  List<int> get slots => widget.slots;
  int get active => selected ?? slots.indexOf(-1);
  void put(int slot, int id) {
    if (widget.locked || slot < 0) return;
    final result = List.of(slots);
    final old = result.indexOf(id);
    if (old >= 0 && id != -1) result[old] = result[slot];
    result[slot] = id;
    setState(() => selected = id == -1 ? slot : null);
    history.add(List.of(slots));
    widget.change(result);
  }

  Future<void> pick(int index) async {
    setState(() => selected = index);
    final choice = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: const Color(0xfffff8ec),
        builder: (sheet) => ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(sheet).height * .72),
            child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 36),
                children: [
                  Text('Choose block ${index + 1}',
                      style: const TextStyle(
                          fontFamily: 'Lilita', fontSize: 24, color: _ink)),
                  const SizedBox(height: 8),
                  for (final (id, _) in widget.question.options.indexed)
                    if (!slots.contains(id))
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: block(id, () => Navigator.pop(sheet, id),
                              inTray: true)),
                ])));
    if (mounted && choice != null) put(index, choice);
  }

  Widget block(int id, VoidCallback? tap, {bool inTray = false}) {
    final text = widget.question.options[id];
    final (color, icon) = text.startsWith('for ') || text.startsWith('if ')
        ? (const Color(0xffffbe54), Icons.repeat_rounded)
        : text.startsWith('int ') && text.contains('(')
            ? (const Color(0xffc1a6ff), Icons.functions_rounded)
            : text.startsWith('int ')
                ? (const Color(0xff8edaff), Icons.data_object_rounded)
                : text.startsWith('return') || text.startsWith('std::cout')
                    ? (const Color(0xffffa6bb), Icons.output_rounded)
                    : (const Color(0xff69e2bb), Icons.calculate_rounded);
    final face = Semantics(
        button: true,
        child: GestureDetector(
            onTap: tap,
            child: CustomPaint(
                painter: _PuzzlePiece(color),
                child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 13, 9, 11),
                    child: Row(children: [
                      Icon(icon, size: 18, color: _ink),
                      const SizedBox(width: 7),
                      Expanded(
                          child: Text(text,
                              style: const TextStyle(
                                  color: _ink,
                                  fontFamily: 'JetBrains Mono',
                                  fontSize: 13,
                                  height: 1.4,
                                  fontWeight: FontWeight.bold))),
                      if (!widget.locked && !inTray)
                        const Icon(Icons.drag_indicator_rounded,
                            color: _ink, size: 16)
                    ])))));
    if (widget.locked || inTray) return face;
    return LayoutBuilder(
        builder: (c, box) => LongPressDraggable<int>(
            data: id,
            delay: const Duration(milliseconds: 180),
            feedback: Material(
                color: Colors.transparent,
                child: SizedBox(width: box.maxWidth, child: face)),
            childWhenDragging: Opacity(opacity: .35, child: face),
            child: face));
  }

  Widget slot(int i) {
    final id = slots[i];
    return DragTarget<int>(
        onWillAcceptWithDetails: (data) => !widget.locked,
        onAcceptWithDetails: (data) => put(i, data.data),
        builder: (c, hover, _) {
          final marked = !widget.locked && (hover.isNotEmpty || active == i);
          return AnimatedContainer(
              duration: const Duration(milliseconds: 130),
              padding: const EdgeInsets.fromLTRB(3, 3, 3, 7),
              decoration: BoxDecoration(
                  color: marked ? const Color(0xffefe7ff) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      width: 2,
                      color: marked ? _purple : const Color(0xffdbd5ec))),
              child: id < 0
                  ? TextButton(
                      onPressed: () => pick(i),
                      child: Row(children: [
                        CircleAvatar(
                            radius: 13,
                            backgroundColor:
                                marked ? _purple : const Color(0xffeee9fa),
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    color: marked ? Colors.white : _purple,
                                    fontWeight: FontWeight.w800))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Text(
                                widget
                                        .question
                                        .options[
                                            widget.question.correctOrder[i]]
                                        .startsWith('for ')
                                    ? 'Add loop'
                                    : 'Add block',
                                style: const TextStyle(
                                    color: _purple,
                                    fontWeight: FontWeight.w800))),
                        const Icon(Icons.add_rounded, color: _purple)
                      ]))
                  : Row(children: [
                      Expanded(
                          child:
                              block(id, widget.locked ? null : () => pick(i))),
                      if (!widget.locked)
                        IconButton(
                            tooltip: 'Remove block ${i + 1}',
                            onPressed: () => put(i, -1),
                            icon: const Icon(Icons.close_rounded, size: 18),
                            constraints: const BoxConstraints.tightFor(
                                width: 34, height: 44),
                            padding: EdgeInsets.zero)
                    ]));
        });
  }

  @override
  Widget build(BuildContext context) {
    var index = 0;
    final lines = <Widget>[];
    for (final line in widget.question.code!.split('\n')) {
      final depth = line.length - line.trimLeft().length;
      final opening = line.endsWith('{');
      lines.add(Row(children: [
        SizedBox(
            width: 24,
            child: Text('${lines.length + 1}',
                style: const TextStyle(
                    color: Color(0xffbdb8dc),
                    fontSize: 12,
                    fontFamily: 'JetBrains Mono'))),
        Expanded(
            child: Padding(
                padding: EdgeInsets.only(left: depth * 5.0, bottom: 5),
                child: line.contains('___')
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                            slot(index++),
                            if (opening)
                              const Text('{',
                                  style: TextStyle(
                                      fontFamily: 'JetBrains Mono',
                                      color: Colors.white))
                          ])
                    : Text(line.trimLeft(),
                        style: const TextStyle(
                            fontFamily: 'JetBrains Mono',
                            color: Colors.white,
                            fontWeight: FontWeight.bold))))
      ]));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!widget.locked)
        const Text(
            'Tap a slot to choose a piece. Hold and drag to swap. Some pieces are extras.'),
      const SizedBox(height: 12),
      CompilerPanel(
          slots: slots,
          locked: widget.locked,
          undo: history.isEmpty
              ? null
              : () {
                  setState(() => selected = null);
                  widget.change(history.removeLast());
                },
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch, children: lines)),
      if (!widget.locked && slots.any((v) => v >= 0))
        Align(
            alignment: Alignment.centerRight,
            child: TextButton(
                onPressed: () {
                  history.add(List.of(slots));
                  setState(() => selected = null);
                  widget.change(List.filled(slots.length, -1));
                },
                child: const Text('Clear'))),
      if (!widget.locked) ...[
        const SizedBox(height: 12),
        Text(
            active < 0
                ? 'Select a block above to replace it'
                : 'Pieces for block ${active + 1}',
            style: const TextStyle(fontFamily: 'Lilita', fontSize: 19)),
        for (final (id, _) in widget.question.options.indexed)
          if (!slots.contains(id))
            Padding(
                key: ValueKey(id),
                padding: const EdgeInsets.only(top: 9, bottom: 3),
                child: block(id, active < 0 ? null : () => put(active, id))),
      ]
    ]);
  }
}

class _PuzzlePiece extends CustomPainter {
  const _PuzzlePiece(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Path()
      ..moveTo(9, 0)
      ..lineTo(24, 0)
      ..lineTo(29, 5)
      ..lineTo(43, 5)
      ..lineTo(48, 0)
      ..lineTo(w - 9, 0)
      ..quadraticBezierTo(w, 0, w, 9)
      ..lineTo(w, h - 9)
      ..quadraticBezierTo(w, h, w - 9, h)
      ..lineTo(48, h)
      ..lineTo(43, h + 5)
      ..lineTo(29, h + 5)
      ..lineTo(24, h)
      ..lineTo(9, h)
      ..quadraticBezierTo(0, h, 0, h - 9)
      ..lineTo(0, 9)
      ..quadraticBezierTo(0, 0, 9, 0)
      ..close();
    canvas.drawPath(p.shift(const Offset(0, 2)), Paint()..color = _ink);
    canvas.drawPath(p, Paint()..color = color);
    canvas.drawPath(
        p,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = _ink);
  }

  @override
  bool shouldRepaint(_PuzzlePiece old) => color != old.color;
}
