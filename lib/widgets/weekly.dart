import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const lagoon = Color(0xff103f51),
    sea = Color(0xff087568),
    foam = Color(0xffe4faf4);
const _heading =
    TextStyle(fontFamily: 'Lilita', fontSize: 26, height: 1.1, color: lagoon);

class LobbyForm extends StatefulWidget {
  const LobbyForm(
      {super.key,
      required this.name,
      required this.join,
      this.preview = false});
  final String name;
  final bool preview;
  final Future<void> Function(String, String) join;
  @override
  State<LobbyForm> createState() => _LobbyFormState();
}

class _LobbyFormState extends State<LobbyForm> {
  final code = TextEditingController();
  late final name = TextEditingController(text: widget.name);
  bool busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    code.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy) return;
    FocusScope.of(context).unfocus();
    final key = code.text.trim().toUpperCase();
    if (key.isEmpty || name.text.trim().isEmpty) {
      setState(() => error = 'Enter a lobby code and your name.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.join(key, name.text.trim());
    } catch (e) {
      if (mounted)
        setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: lagoon, borderRadius: BorderRadius.circular(26)),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('WEEKLY',
                        style: TextStyle(
                            color: Color(0xff84f4d7),
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text('Join your class',
                        style: _heading.copyWith(color: Colors.white)),
                    const SizedBox(height: 10),
                    const Text(
                        'Practice together and see how your class is doing.',
                        style: TextStyle(color: Colors.white, height: 1.3))
                  ])),
              SvgPicture.asset('assets/art/map_wave.svg',
                  width: 84, height: 110)
            ])),
        const SizedBox(height: 24),
        Text(
            widget.preview
                ? 'Offline Lab · Use code SPARK6 for Assignment 6. Live codes work in the connected app.'
                : 'Enter the code your instructor shared with you.',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 16),
        TextField(
            controller: code,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            maxLength: 20,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
                labelText: 'Lobby code',
                counterText: '',
                prefixIcon: Icon(Icons.key_rounded),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18)))),
        const SizedBox(height: 16),
        TextField(
            controller: name,
            readOnly: !widget.preview,
            maxLength: 30,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
                labelText: 'Leaderboard name',
                counterText: '',
                prefixIcon: const Icon(Icons.person_rounded),
                filled: true,
                fillColor: Colors.white,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                helperText: widget.preview
                    ? 'Visible in this Lab lobby'
                    : 'Your profile name is visible to classmates.',
                helperMaxLines: 2)),
        if (error != null)
          Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(error!,
                  style: const TextStyle(color: Color(0xffa12d24)))),
        const SizedBox(height: 20),
        FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: sea,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 54)),
            onPressed: busy ? null : submit,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(busy ? 'Joining…' : 'Join a class'))
      ]);
}

class WeeklyBanner extends StatelessWidget {
  const WeeklyBanner(
      {super.key,
      required this.lobby,
      required this.title,
      required this.done,
      required this.total,
      this.practice,
      this.practiceLabel,
      required this.board});
  final String? practiceLabel;
  final VoidCallback? practice;
  final String lobby, title;
  final int done, total;
  final VoidCallback board;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(20),
      decoration:
          BoxDecoration(color: lagoon, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(lobby,
            style: const TextStyle(
                color: Color(0xff84f4d7),
                fontWeight: FontWeight.w800,
                fontSize: 15)),
        Row(children: [
          Expanded(
              child: Text(title,
                  style: _heading.copyWith(color: Colors.white, fontSize: 23))),
          SvgPicture.asset('assets/art/map_think.svg', width: 76, height: 94)
        ]),
        const SizedBox(height: 8),
        Text('$done of $total levels complete',
            style: const TextStyle(color: Colors.white)),
        const SizedBox(height: 8),
        LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            minHeight: 9,
            borderRadius: BorderRadius.circular(10),
            color: const Color(0xff75ead0),
            backgroundColor: Colors.white24),
        const SizedBox(height: 18),
        if (practice != null)
          FilledButton.icon(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xff84f4d7),
                  foregroundColor: lagoon,
                  minimumSize: const Size(0, 54)),
              onPressed: practice,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(practiceLabel!, textAlign: TextAlign.center)),
        const SizedBox(height: 6),
        TextButton.icon(
            style: TextButton.styleFrom(
                foregroundColor: Colors.white, minimumSize: const Size(0, 48)),
            onPressed: board,
            icon: const Icon(Icons.emoji_events_rounded,
                color: Color(0xffffd449)),
            label: const Text('Class leaderboard'))
      ]));
}

Future<void> showStandings(
        BuildContext context, String title, List members, int total) =>
    showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: foam,
        builder: (c) => SafeArea(
            child: FractionallySizedBox(
                heightFactor: .76,
                child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    children: [
                      const Text('Class leaderboard', style: _heading),
                      const SizedBox(height: 6),
                      Text(title),
                      const SizedBox(height: 8),
                      const Text(
                          'Ranked by completed levels. Equal scores share a rank.'),
                      const SizedBox(height: 18),
                      for (final m in members)
                        Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Material(
                                color:
                                    m['self'] == true ? lagoon : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                child: ListTile(
                                    textColor: m['self'] == true
                                        ? Colors.white
                                        : lagoon,
                                    leading: CircleAvatar(
                                        backgroundColor: m['rank'] == 1
                                            ? const Color(0xffffd449)
                                            : foam,
                                        foregroundColor: lagoon,
                                        child: Text("${m['rank']}")),
                                    title: Text(
                                        "${m['name']}${m['self'] == true ? ' · You' : ''}",
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800)),
                                    trailing: Text("${m['done']} / $total")))),
                      if (members.length <= 1)
                        const Text(
                            'More classmates will appear here as they join.')
                    ]))));
