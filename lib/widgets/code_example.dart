import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/curriculum.dart';

const _ink = Color(0xff242442);
const _cream = Color(0xfffff8ec);
const _purple = Color(0xff6541b8);
const _yellow = Color(0xffffd449);
const _code = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontWeight: FontWeight.w500,
    fontSize: 13,
    height: 1.62,
    color: Color(0xfff6f4ff));

// Highlight only tokens we recognize. Code is never interpreted or executed.
final _tokens = RegExp(
    r'''//.*|"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|#{1}include|\b(?:int|bool|char|double|class|void|const|if|else|for|while|return|struct|auto|try|catch|public|private|virtual|override|template|break|switch|case|default|namespace)\b|\bstd::\w+|\b(?:true|false|nullptr|\d+(?:\.\d+)?)\b|_{3,}''');

List<InlineSpan> _highlight(String line, String? inserted, bool fill) {
  // Split the hole before tokenizing so std::___ and quoted blanks work too.
  final hole = fill ? RegExp(r'_{3,}').firstMatch(line) : null;
  if (hole != null) {
    return [
      ..._highlight(line.substring(0, hole.start), null, false),
      TextSpan(
          text: inserted ?? '  ?  ',
          style: const TextStyle(
              backgroundColor: _yellow,
              color: _ink,
              fontWeight: FontWeight.w900)),
      ..._highlight(line.substring(hole.end), null, false),
    ];
  }
  final parts = <InlineSpan>[];
  var end = 0;
  for (final match in _tokens.allMatches(line)) {
    if (match.start > end)
      parts.add(TextSpan(text: line.substring(end, match.start)));
    final token = match[0]!;
    final c = token[0];
    final color = token.startsWith('//')
        ? const Color(0xffb7bad7)
        : c == '"' || c == "'"
            ? const Color(0xffffda88)
            : token.startsWith('std::')
                ? const Color(0xff90eada)
                : RegExp(r'^\d|^(true|false|nullptr)$').hasMatch(token)
                    ? const Color(0xffffb39e)
                    : const Color(0xffceb2ff);
    parts.add(TextSpan(text: token, style: TextStyle(color: color)));
    end = match.end;
  }
  if (end < line.length) parts.add(TextSpan(text: line.substring(end)));
  return parts;
}

class CodeExample extends StatelessWidget {
  const CodeExample(this.source,
      {super.key,
      this.blank = false,
      this.inserted,
      this.activeLine,
      this.activeKey,
      this.allowCopy = false});
  final String source;
  final String? inserted;
  final bool blank, allowCopy;
  final int? activeLine;
  final GlobalKey? activeKey;

  @override
  Widget build(BuildContext context) {
    final lines = source.split('\n');
    final spoken = blank
        ? source.replaceFirst(RegExp(r'_{3,}'), inserted ?? 'blank')
        : source;
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 14),
        decoration:
            BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(20)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
              padding: const EdgeInsets.only(left: 8, right: 4),
              child: Row(children: [
                const Icon(Icons.code_rounded,
                    color: Color(0xff90eada), size: 23),
                const SizedBox(width: 7),
                const Expanded(
                    child: Text('C++',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: Colors.white))),
                if (allowCopy)
                  IconButton(
                      tooltip: 'Copy example',
                      icon: const Icon(Icons.copy_rounded,
                          color: Color(0xffd9cdfd), size: 20),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: source));
                        if (context.mounted)
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Example copied'),
                                  duration: Duration(seconds: 2)));
                      })
                else if (activeLine != null)
                  Text('Line $activeLine',
                      style: const TextStyle(
                          color: _yellow, fontWeight: FontWeight.w800))
                else
                  const SizedBox(height: 32),
              ])),
          const SizedBox(height: 4),
          Semantics(
              container: true,
              label: 'C++ code: $spoken',
              excludeSemantics: true,
              child: Column(children: [
                for (final (i, line) in lines.indexed)
                  Container(
                      key: activeLine == i + 1 ? activeKey : null,
                      padding: const EdgeInsets.fromLTRB(6, 2, 6, 2),
                      decoration: BoxDecoration(
                          color: activeLine == i + 1
                              ? const Color(0xff44406b)
                              : null,
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                                width:
                                    MediaQuery.textScalerOf(context).scale(22),
                                child: Text((i + 1).toString(),
                                    style: _code.copyWith(
                                        fontSize: 12,
                                        color: activeLine == i + 1
                                            ? _yellow
                                            : const Color(0xffb1afce)))),
                            const SizedBox(width: 4),
                            Expanded(
                                child: Text.rich(
                                    TextSpan(
                                        children:
                                            _highlight(line, inserted, blank)),
                                    style: _code,
                                    softWrap: true)),
                          ])),
              ])),
        ]));
  }
}

class CodeWalkthrough extends StatefulWidget {
  const CodeWalkthrough(this.lesson, {super.key});
  final Lesson lesson;
  @override
  State<CodeWalkthrough> createState() => _CodeWalkthroughState();
}

class _CodeWalkthroughState extends State<CodeWalkthrough> {
  int index = 0;
  final active = GlobalKey();
  final details = ScrollController();
  @override
  void dispose() {
    details.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    reveal();
  }

  void reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (details.hasClients) details.jumpTo(0);
      if (active.currentContext != null)
        Scrollable.ensureVisible(active.currentContext!,
            alignment: .42,
            curve: Curves.easeOutCubic,
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 250));
    });
  }

  void move(int value) {
    setState(() => index = value);
    reveal();
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final steps = lesson.walkthrough;
    final step = steps[index];
    final last = index == steps.length - 1;
    final small = MediaQuery.sizeOf(context).height < 540;
    return Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
            backgroundColor: _cream,
            foregroundColor: _ink,
            title: Text(
                'Step ' +
                    (index + 1).toString() +
                    ' of ' +
                    steps.length.toString(),
                style: const TextStyle(fontFamily: 'Lilita', fontSize: 22)),
            actions: [
              IconButton(
                  tooltip: 'Restart example',
                  onPressed: () => move(0),
                  icon: const Icon(Icons.replay_rounded))
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Padding(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, small ? 4 : 16),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                    LinearProgressIndicator(
                                        value: (index + 1) / steps.length,
                                        color: _purple,
                                        backgroundColor:
                                            const Color(0xffe4dafa),
                                        minHeight: 7,
                                        borderRadius: BorderRadius.circular(6)),
                                    SizedBox(height: small ? 6 : 16),
                                    Flexible(
                                        flex: 6,
                                        child: SingleChildScrollView(
                                            primary: false,
                                            child: CodeExample(lesson.example,
                                                activeLine: step.line,
                                                activeKey: active))),
                                    SizedBox(height: small ? 4 : 12),
                                    Flexible(
                                        flex: 5,
                                        child: Scrollbar(
                                            controller: details,
                                            child: SingleChildScrollView(
                                                controller: details,
                                                child: Semantics(
                                                    liveRegion: true,
                                                    child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .stretch,
                                                        children: [
                                                          Container(
                                                              padding:
                                                                  const EdgeInsets.all(
                                                                      14),
                                                              decoration: BoxDecoration(
                                                                  color: const Color(
                                                                      0xffdaf7eb),
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                          16)),
                                                              child: Text(
                                                                  step.state,
                                                                  style: const TextStyle(
                                                                      fontFamily:
                                                                          'JetBrains Mono',
                                                                      fontSize:
                                                                          15,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                      height:
                                                                          1.4,
                                                                      color: Color(
                                                                          0xff115e51)))),
                                                          const SizedBox(
                                                              height: 12),
                                                          Text(step.note,
                                                              style: const TextStyle(
                                                                  fontSize: 18,
                                                                  color: _ink,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  height: 1.4)),
                                                        ]))))),
                                  ])),
                              SizedBox(height: small ? 4 : 12),
                              Row(children: [
                                IconButton.outlined(
                                    tooltip: 'Previous step',
                                    onPressed: index == 0
                                        ? null
                                        : () => move(index - 1),
                                    style: IconButton.styleFrom(
                                        minimumSize: const Size.square(52)),
                                    icon: const Icon(Icons.arrow_back_rounded)),
                                const SizedBox(width: 12),
                                Expanded(
                                    child: FilledButton(
                                        style: FilledButton.styleFrom(
                                            minimumSize: const Size(0, 54),
                                            backgroundColor: _purple,
                                            foregroundColor: Colors.white),
                                        onPressed: last
                                            ? () => Navigator.pop(context)
                                            : () => move(index + 1),
                                        child: Text(last
                                            ? 'Back to lesson'
                                            : 'Next step →'))),
                              ]),
                            ]))))));
  }
}
