import 'package:flutter/material.dart';

typedef Medal = ({int goal, String name, IconData icon, Color color});
List<Medal> medals(int total) => [
      (
        goal: 1,
        name: 'First spark',
        icon: Icons.bolt_rounded,
        color: const Color(0xffffd449)
      ),
      (
        goal: 3,
        name: 'Finding your rhythm',
        icon: Icons.equalizer_rounded,
        color: const Color(0xff67daca)
      ),
      (
        goal: 6,
        name: 'Getting warmer',
        icon: Icons.local_fire_department_rounded,
        color: const Color(0xffff9774)
      ),
      (
        goal: 12,
        name: 'Problem solver',
        icon: Icons.extension_rounded,
        color: const Color(0xffc6adff)
      ),
      (
        goal: 18,
        name: 'Code explorer',
        icon: Icons.explore_rounded,
        color: const Color(0xff82cff9)
      ),
      (
        goal: total,
        name: 'Foundry graduate',
        icon: Icons.school_rounded,
        color: const Color(0xffffd449)
      )
    ]
        .where((m) =>
            m.goal <= total &&
            (m.goal != total || m.name == 'Foundry graduate' || total == 1) &&
            (total != 1 || m.name == 'First spark'))
        .toList();

const streakMedal = (
  goal: 0,
  name: 'Three-day streak',
  icon: Icons.local_fire_department_rounded,
  color: Color(0xffff9774)
);
const perfectMedal = (
  goal: 0,
  name: 'Perfect round!',
  icon: Icons.stars_rounded,
  color: Color(0xffffd449)
);
const dailyMedal = (
  goal: 0,
  name: 'Daily goal met',
  icon: Icons.flag_rounded,
  color: Color(0xff67daca)
);
const _ink = Color(0xff242442);

class MedalIcon extends StatelessWidget {
  const MedalIcon(this.medal, {super.key, this.earned = true});
  final Medal medal;
  final bool earned;
  @override
  Widget build(BuildContext context) => Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: earned ? medal.color : const Color(0xffeeeaf7),
          border: Border.all(color: _ink, width: 2),
          boxShadow: const [BoxShadow(color: _ink, offset: Offset(0, 3))]),
      child: Icon(medal.icon,
          size: 31, color: earned ? _ink : const Color(0xff70668c)));
}

class MedalRow extends StatelessWidget {
  const MedalRow(this.medal, this.done, {super.key});
  final Medal medal;
  final int done;
  @override
  Widget build(BuildContext context) {
    final earned = done >= medal.goal;
    return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Material(
            color: earned
                ? Color.alphaBlend(
                    medal.color.withValues(alpha: .22), Colors.white)
                : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: const BorderSide(color: _ink, width: 1.6)),
            child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: earned ? () => playMedals(context, [medal]) : null,
                child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      MedalIcon(medal, earned: earned),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(medal.name,
                                style: const TextStyle(
                                    fontFamily: 'Lilita',
                                    fontSize: 20,
                                    color: _ink)),
                            const SizedBox(height: 5),
                            Text(earned
                                ? 'Tap to replay'
                                : '$done of ${medal.goal} lessons'),
                            if (!earned)
                              Padding(
                                  padding: const EdgeInsets.only(top: 9),
                                  child: LinearProgressIndicator(
                                      value: done / medal.goal,
                                      minHeight: 7,
                                      borderRadius: BorderRadius.circular(5),
                                      color: const Color(0xff6541b8),
                                      backgroundColor: const Color(0xffeeeaf7)))
                          ])),
                      if (earned)
                        const Icon(Icons.check_circle_rounded,
                            color: Color(0xff14705e), semanticLabel: 'Earned')
                    ])))));
  }
}

OverlayEntry? _current;
void playMedals(BuildContext context, List<Medal> awards) {
  if (awards.isEmpty) return;
  _current?.remove();
  final still = MediaQuery.disableAnimationsOf(context);
  late OverlayEntry entry;
  entry = OverlayEntry(
      builder: (context) => Positioned.fill(
          child: SafeArea(
              child: Align(
                  alignment: Alignment.center,
                  child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: awards.length.toDouble()),
                      duration: Duration(milliseconds: 2100 * awards.length),
                      builder: (context, value, _) {
                        final i = value.floor().clamp(0, awards.length - 1);
                        final m = awards[i];
                        final phase = value - i;
                        final scale = still
                            ? 1.0
                            : Curves.easeOutBack
                                .transform((phase * 5).clamp(0, 1));
                        return Transform.scale(
                            scale: scale,
                            child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Material(
                                    elevation: 9,
                                    color: _ink,
                                    borderRadius: BorderRadius.circular(26),
                                    child: ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 350),
                                        child: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                                16, 16, 0, 16),
                                            child: Row(children: [
                                              MedalIcon(m),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                  child: Semantics(
                                                      key: const ValueKey('award-announcement'),liveRegion: true,
                                                      child: Column(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                                m.goal == 0
                                                                    ? 'ACHIEVEMENT'
                                                                    : 'MILESTONE EARNED',
                                                                style: TextStyle(
                                                                    color:
                                                                        m.color,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w900,
                                                                    fontSize:
                                                                        12)),
                                                            Text(m.name,
                                                                style: const TextStyle(
                                                                    fontFamily:
                                                                        'Lilita',
                                                                    fontSize:
                                                                        23,
                                                                    color: Colors
                                                                        .white))
                                                          ]))),
                                              IconButton(
                                                  tooltip: 'Close celebration',
                                                  icon: const Icon(
                                                      Icons.close_rounded,
                                                      color: Colors.white),
                                                  onPressed: () =>
                                                      _close(entry))
                                            ]))))));
                      },
                      onEnd: () => _close(entry))))));
  _current = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
}

void _close(OverlayEntry entry) {
  if (_current == entry) {
    entry.remove();
    _current = null;
  }
}
