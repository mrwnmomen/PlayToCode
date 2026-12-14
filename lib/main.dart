import 'widgets/mistake_notebook.dart';
import 'package:playtocode/widgets/streak_flame.dart';
import 'widgets/current_lesson_jump.dart';
import 'widgets/practice_topics.dart';
import 'widgets/medals.dart';
import 'widgets/weekly.dart';
import 'dart:convert';
import 'widgets/button_pop.dart';
import 'services/lesson_effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'services/app_state.dart';
import 'screens/lesson_screen.dart';
import 'screens/online_portal.dart';
import 'screens/lesson_intro_screen.dart';
import 'widgets/glass_navigation.dart';
import 'widgets/campaign_islands.dart';

const ink = Color(0xff242442),
    cream = Color(0xfffff8ec),
    yellow = Color(0xffffd449),
    purple = Color(0xff7958ed),
    mint = Color(0xff32c7ac),
    orange = Color(0xffff6638);
ThemeData playToCodeTheme() => ThemeData(
    useMaterial3: true,
    splashFactory: const ButtonPopFactory(),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: const Color(0x142e2544),
      indicatorColor: menuHighlight,
      iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
            color:
                states.contains(WidgetState.selected) ? menuAccent : menuMuted,
            size: 26,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
            color:
                states.contains(WidgetState.selected) ? menuAccent : menuMuted,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
          )),
    ),
    fontFamily: 'Baloo',
    scaffoldBackgroundColor: cream,
    colorScheme: ColorScheme.fromSeed(seedColor: purple, surface: cream),
    textTheme: const TextTheme(
        headlineLarge:
            TextStyle(fontFamily: 'Lilita', fontSize: 38, color: ink),
        headlineMedium:
            TextStyle(fontFamily: 'Lilita', fontSize: 28, color: ink),
        titleLarge: TextStyle(fontFamily: 'Lilita', fontSize: 22, color: ink)),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: yellow,
            foregroundColor: ink,
            minimumSize: const Size(0, 54),
            textStyle: const TextStyle(
                fontFamily: 'Baloo', fontWeight: FontWeight.w800, fontSize: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(17),
                side: const BorderSide(color: ink, width: 2)))),
    dialogTheme: DialogThemeData(
        backgroundColor: cream,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(26),
            side: const BorderSide(color: ink, width: 1.5)),
        titleTextStyle:
            const TextStyle(fontFamily: 'Lilita', fontSize: 24, color: ink),
        contentTextStyle: const TextStyle(
            fontFamily: 'Baloo', fontSize: 16, color: ink, height: 1.35)),
    cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xffddd7ea)))));

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LessonEffects.audioEnabled = true;
  runApp(const PlayToCode());
}

class PlayToCode extends StatefulWidget {
  const PlayToCode({super.key});
  @override
  State<PlayToCode> createState() => _PlayToCodeState();
}

class _PlayToCodeState extends State<PlayToCode> {
  final state = AppState();
  bool loaded = false;
  String? error;
  @override
  void initState() {
    super.initState();
    if (const bool.fromEnvironment('LOCAL_ONLY')) {
      LessonEffects.soundOn = () => state.sound;
      load();
    }
  }

  Future<void> load() async {
    try {
      await state.load();
      if (mounted) setState(() => loaded = true);
    } catch (e) {
      if (mounted) setState(() => error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
      title: 'PlayToCode · Spark Foundry',
      debugShowCheckedModeBanner: false,
      theme: playToCodeTheme(),
      home: const bool.fromEnvironment('LOCAL_ONLY')
          ? (!loaded
              ? Scaffold(
                  body: Center(
                      child: error == null
                          ? const CircularProgressIndicator()
                          : Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('The foundry could not open.'),
                                    Text(error!),
                                    FilledButton(
                                        onPressed: () {
                                          setState(() => error = null);
                                          load();
                                        },
                                        child: const Text('Try again'))
                                  ]))))
              : ListenableBuilder(
                  listenable: state,
                  builder: (_, __) => state.onboarded
                      ? Foundry(state: state)
                      : Welcome(state: state)))
          : const OnlinePortal());
}

Future<T?> settledDialog<T>(
    {required BuildContext context, required WidgetBuilder builder}) async {
  final route = DialogRoute<T>(context: context, builder: builder);
  final result = await Navigator.of(context).push(route);
  await route.completed;
  return result;
}

class Hex extends StatelessWidget {
  final String pose;
  final double size;
  const Hex({super.key, this.pose = 'wave', this.size = 130});
  @override
  Widget build(BuildContext context) =>
      SvgPicture.asset('assets/art/hex_$pose.svg',
          width: size,
          height: size,
          semanticsLabel: 'Hex, your coding companion');
}

class Panel extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  const Panel(
      {super.key,
      required this.child,
      this.color = Colors.white,
      this.padding = const EdgeInsets.all(20)});
  @override
  Widget build(BuildContext context) => Material(
      color: color,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: ink, width: 1.5)),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child));
}

Widget title(BuildContext c, String label) =>
    Text(label, style: Theme.of(c).textTheme.headlineMedium);
Widget caption(String t) => Text(t,
    style: const TextStyle(
        color: purple,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.5));

class Welcome extends StatefulWidget {
  final AppState state;
  const Welcome({super.key, required this.state});
  @override
  State<Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  final name = TextEditingController();
  int goal = 5;
  bool setup = false;
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => setup ? _setup(c) : _welcome(c);
  Widget _welcome(BuildContext c) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
          backgroundColor: purple,
          body: SafeArea(
              bottom: false,
              child: Column(children: [
                Expanded(
                    child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                        child: Column(children: [
                          Container(
                              height: 30,
                              width: 216,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: yellow,
                                  borderRadius: BorderRadius.circular(30)),
                              child: const Text('A LITTLE PLAY. A LOT OF CODE.',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: ink,
                                      fontWeight: FontWeight.w800))),
                          const SizedBox(height: 16),
                          const Text('PlayToCode',
                              style: TextStyle(
                                  fontFamily: 'Lilita',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 38,
                                  height: 42 / 38,
                                  color: Colors.white)),
                          const SizedBox(height: 16),
                          SizedBox(
                              height: 300,
                              width: 342,
                              child:
                                  Stack(alignment: Alignment.center, children: [
                                SvgPicture.asset(
                                    'assets/art/welcome_circle.svg',
                                    width: 264,
                                    height: 264),
                                SvgPicture.asset('assets/art/welcome_hex.svg',
                                    width: 268, height: 268),
                                Positioned(
                                    top: 44,
                                    right: 24,
                                    child: SvgPicture.asset(
                                        'assets/art/welcome_star.svg',
                                        width: 30,
                                        height: 30)),
                                Positioned(
                                    left: 0,
                                    bottom: 38,
                                    child: Transform.rotate(
                                        angle: .1,
                                        child:
                                            _welcomeChip('{ hello }', mint))),
                                Positioned(
                                    right: 32,
                                    bottom: 24,
                                    child: Transform.rotate(
                                        angle: -.12,
                                        child:
                                            _welcomeChip('+1 spark', yellow))),
                              ])),
                          const SizedBox(height: 16),
                          const Text('Turn curiosity\ninto superpowers.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontFamily: 'Lilita',
                                  fontWeight: FontWeight.w600,
                                  fontSize: 30,
                                  height: 34 / 30,
                                  color: Colors.white)),
                          const SizedBox(height: 16),
                          const Text(
                              'Bite-sized coding games. Big “I did it!” energy. Hex will guide every step.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 16,
                                  height: 23 / 16,
                                  color: Colors.white)),
                          const SizedBox(height: 16),
                          Wrap(
                              spacing: 16,
                              alignment: WrapAlignment.center,
                              children: [
                                _welcomeChip(
                                    '5 min / day', const Color(0xffe7deff)),
                                _welcomeChip('No experience? Great.',
                                    const Color(0xffd9f6e9))
                              ]),
                        ]))),
                Container(
                    color: cream,
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
                    child: SafeArea(
                        top: false,
                        child: Column(children: [
                          SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                  onPressed: () => setState(() => setup = true),
                                  child: const Text("Let's play →"))),
                          const SizedBox(height: 14),
                          const Text('Your progress is saved on this device',
                              style: TextStyle(
                                  fontSize: 13, color: Color(0xff66657e)))
                        ]))),
              ]))));
  Widget _welcomeChip(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(30)),
      child: Text(text,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w800, color: ink)));
  Widget _setup(BuildContext c) => Scaffold(
      body: SafeArea(
          child: Center(
              child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: ListView(padding: const EdgeInsets.all(28), children: [
                    const SizedBox(height: 24),
                    caption('A LITTLE PLAY. A LOT OF CODE.'),
                    Text('PlayToCode',
                        style: Theme.of(c).textTheme.headlineLarge),
                    const SizedBox(height: 24),
                    const Center(child: Hex(size: 230)),
                    title(
                        c,
                        setup
                            ? 'Make yourself at home.'
                            : 'Turn curiosity into superpowers.'),
                    const SizedBox(height: 12),
                    Text(
                        setup
                            ? 'Choose a name and a daily question goal. Your learning journey is saved on this device.'
                            : 'Learn C++ in small steps. Build real understanding with examples, challenges and a companion who welcomes mistakes.',
                        style: const TextStyle(fontSize: 17, height: 1.6)),
                    const SizedBox(height: 24),
                    if (setup) ...[
                      TextField(
                          controller: name,
                          maxLength: 25,
                          decoration: const InputDecoration(
                              labelText: 'Your name',
                              hintText: 'Coder',
                              border: OutlineInputBorder())),
                      const SizedBox(height: 16),
                      const Text('Questions per day',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      Wrap(
                          spacing: 10,
                          children: [5, 10, 15]
                              .map((n) => ChoiceChip(
                                  label: Text('$n questions'),
                                  selected: goal == n,
                                  onSelected: (_) => setState(() => goal = n)))
                              .toList()),
                      const SizedBox(height: 24)
                    ],
                    FilledButton(
                        onPressed: () {
                          if (setup) {
                            widget.state.finishOnboarding(
                                name.text.trim().isEmpty
                                    ? 'Coder'
                                    : name.text.trim(),
                                goal);
                          } else {
                            setState(() => setup = true);
                          }
                        },
                        child: Text(
                            setup ? 'Enter my foundry →' : "Let's play →")),
                    const SizedBox(height: 18),
                    const Text(
                        'No account required. No lives to run out of.\nJust a little practice, every day.',
                        textAlign: TextAlign.center)
                  ])))));
}

class Foundry extends StatefulWidget {
  final AppState state;
  final Widget? cloudPanel;
  const Foundry({super.key, required this.state, this.cloudPanel});
  @override
  State<Foundry> createState() => _FoundryState();
}

class _FoundryState extends State<Foundry> {
  int tab = 0;
  static final _weeks = Expando<AppState>();
  static final _rosters = Expando<Map<String, Map<String, AppState>>>();
  Map<String, AppState> roster(String sheet) {
    final rooms = _rosters[widget.state] ??= <String, Map<String, AppState>>{};
    return rooms.putIfAbsent(sheet, () => {});
  }

  static final _roomKey = Expando<String>();
  List<Map<String, dynamic>> previewRanks() {
    final all = roster(_roomKey[s]!).values.toList()
      ..sort((a, b) =>
          b.completedLessonIds.length.compareTo(a.completedLessonIds.length));
    return [
      for (final learner in all)
        {
          'self': identical(learner, s),
          'name': learner.name,
          'done': learner.completedLessonIds.length,
          'rank': 1 +
              all
                  .where((other) =>
                      other.completedLessonIds.length >
                      learner.completedLessonIds.length)
                  .length
        }
    ];
  }

  AppState? get weekly => _weeks[widget.state];
  AppState get s => tab == 1 && weekly != null ? weekly! : widget.state;
  Future<void> joinPreview(String code, String name) async {
    if (code != 'SPARK6' && code != '')
      throw Exception(
          'Use SPARK6 for the offline class or open Weekly in the connected app.');
    try {
      final raw = code == 'SPARK6'
          ? await rootBundle.loadString('assets/content/weekly-sample.json',
              cache: false)
          : (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      if (raw == null || raw.length > 850000) throw const FormatException();
      final course =
          Curriculum.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (!mounted) return;
      final room = roster(raw);
      final state = room.putIfAbsent(
          name.toLowerCase(),
          () => AppState.inMemory(course, now: widget.state.now)
            ..finishOnboarding(name, widget.state.dailyGoal));
      _roomKey[state] = raw;
      state.sound = widget.state.sound;
      if (mounted) setState(() => _weeks[widget.state] = state);
    } catch (_) {
      throw Exception('Copy a valid instructor campaign JSON first.');
    }
  }

  Widget onboarding(BuildContext c) => ListView(
          key: const PageStorageKey('lobby'),
          padding: UnderBarContent.listPadding(c, top: 14),
          children: [
            if (s.storageError != null) _saveWarning(),
            LobbyForm(
                name: widget.state.name, preview: true, join: joinPreview),
            const SizedBox(height: 12),
            TextButton.icon(
                icon: const Icon(Icons.content_paste_rounded),
                label: const Text('Paste instructor campaign JSON'),
                onPressed: () async {
                  try {
                    await joinPreview('', widget.state.name);
                  } catch (e) {
                    if (mounted)
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                })
          ]);
  void openSession() => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => LessonScreen(state: s)));
  Future<void> lesson(Lesson l) async {
    if (!s.isUnlocked(l)) return;
    if (s.session != null) {
      await handleActiveSession();
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (introContext) => LessonIntroScreen(
              lesson: l,
              levelNumber: s.lessons.indexOf(l) + 1,
              unitTitle: s.curriculum!.units
                  .firstWhere((u) => u.lessons.contains(l))
                  .title,
              alreadyComplete: s.completedLessonIds.contains(l.id),
              onStart: () {
                Navigator.of(introContext).pop();
                if (s.startLesson(l)) openSession();
              },
            )));
  }

  @override
  Widget build(BuildContext c) => Scaffold(
      backgroundColor: tab == 1 ? foam : cream,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
          forceMaterialTransparency: true,
          backgroundColor: Colors.transparent,
          toolbarHeight: 76,
          titleSpacing: 16,
          actions: tab == 1 && weekly != null
              ? [
                  IconButton(
                      tooltip: 'Switch learner or class',
                      icon: const Icon(Icons.switch_account_rounded),
                      onPressed: () =>
                          setState(() => _weeks[widget.state] = null))
                ]
              : null,
          scrolledUnderElevation: 0,
          title: tab == 0
              ? Row(children: [
                  Expanded(child: statPill('Streak', '${s.streak}', orange)),
                  const SizedBox(width: 12),
                  Expanded(child: statPill('XP', '${s.xp}', mint)),
                  const SizedBox(width: 12),
                  Semantics(
                      button: true,
                      label: 'Open profile',
                      child: GestureDetector(
                          onTap: () {
                            setState(() => tab = 3);
                          },
                          child: Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: yellow,
                                  border: Border.all(color: ink, width: 2),
                                  borderRadius: BorderRadius.circular(30)),
                              child: Text(
                                  s.name.isEmpty
                                      ? 'C'
                                      : s.name.substring(0, 1).toUpperCase(),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800)))))
                ])
              : Text(['Classic', 'Classroom', 'Quests', 'My profile'][tab],
                  style: TextStyle(fontFamily: 'Lilita', color: ink))),
      extendBody: true,
      body: CurrentLessonJump(
          child: UnderBarContent(
              color: tab == 1 ? foam : cream,
              textHeader: tab != 0,
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 780),
                      child: ListenableBuilder(
                          listenable: s,
                          builder: (body, _) => switch (tab) {
                                0 => map(body),
                                1 =>
                                  weekly == null ? onboarding(body) : map(body),
                                2 => quests(body),
                                _ => profile(body)
                              }))))),
      bottomNavigationBar: GlassNavigation(
          selectedIndex: tab, onSelected: (v) => setState(() => tab = v)));
  Widget _saveWarning() =>
      MaterialBanner(content: Text('${s.storageError}'), actions: [
        TextButton(
            onPressed: () => s.retrySave(), child: const Text('Retry save'))
      ]);
  Widget map(BuildContext c) => ListView(
          key: PageStorageKey(
              tab == 0 ? 'campaign' : 'week-${s.curriculum!.id}'),
          padding: UnderBarContent.listPadding(c),
          children: [
            if (s.storageError != null) _saveWarning(),
            if (tab == 1)
              WeeklyBanner(
                  lobby: 'LAB CLASS · ${s.name}',
                  title: s.curriculum!.id == 'pa6-oop-campaign'
                      ? 'Week 6 · C++ objects'
                      : s.curriculum!.title,
                  done: s.completedLessonIds.length,
                  total: s.lessons.length,
                  practiceLabel: s.session != null
                      ? 'Resume · Question ${s.session!.index + 1} of ${s.session!.questionIds.length}'
                      : s.nextLesson == null
                          ? 'Practice this assignment'
                          : s.completedLessonIds.isEmpty
                              ? 'Start assignment'
                              : 'Continue assignment',
                  practice: () {
                    if (s.session != null) {
                      openSession();
                    } else if (s.nextLesson != null) {
                      lesson(s.nextLesson!);
                    } else {
                      _practice(c, s);
                    }
                  },
                  board: () => showStandings(
                      c, s.curriculum!.title, previewRanks(), s.lessons.length))
            else
              Semantics(
                  button: true,
                  child: GestureDetector(
                      onTap: () {
                        if (s.session != null) {
                          openSession();
                          return;
                        }
                        final next = s.nextLesson;
                        if (next != null) {
                          lesson(next);
                        } else if (s.startReview()) {
                          openSession();
                        }
                      },
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 168),
                          child: Panel(
                              color: ink,
                              padding: const EdgeInsets.all(16),
                              child: Row(children: [
                                Expanded(
                                    child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        spacing: 10,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(
                                          s.session != null
                                              ? 'RESUME PRACTICE'
                                              : s.nextLesson == null
                                                  ? 'CAMPAIGN COMPLETE'
                                                  : s.completedLessonIds.isEmpty
                                                      ? 'FOUNDRY ROAD'
                                                      : 'UP NEXT  →',
                                          style: const TextStyle(
                                              color: yellow,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 10,
                                              height: 1.1)),
                                      Text(
                                          s.session != null
                                              ? (s.session!.review
                                                  ? (s.session!.checkpointId ==
                                                          null
                                                      ? 'Review'
                                                      : 'Unit checkpoint')
                                                  : s.lessons
                                                      .firstWhere((l) =>
                                                          l.id ==
                                                          s.session!.lessonId)
                                                      .title)
                                              : s.nextLesson == null
                                                  ? 'Practice again'
                                                  : s.nextLesson!.title,
                                          style: const TextStyle(
                                              fontFamily: 'Lilita',
                                              fontSize: 24,
                                              height: 28 / 24,
                                              color: Colors.white)),
                                      Text(
                                          '${s.completedLessonIds.length} of ${s.lessons.length} lessons complete',
                                          style: const TextStyle(
                                              color: Color(0xffe7deff),
                                              fontSize: 11,
                                              height: 1.1)),
                                      LinearProgressIndicator(
                                          value: s.progress,
                                          color: yellow,
                                          backgroundColor:
                                              const Color(0xffd8d2c7),
                                          minHeight: 8,
                                          borderRadius:
                                              BorderRadius.circular(8))
                                    ])),
                                const SizedBox(width: 12),
                                SvgPicture.asset('assets/art/map_wave.svg',
                                    width: MediaQuery.sizeOf(c).width < 360
                                        ? 68
                                        : 100,
                                    height: 104)
                              ]))))),
            const SizedBox(height: 12),
            OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 52), foregroundColor: ink),
                onPressed: () async {
                  final chosen = await showSyllabus(c, s);
                  if (mounted && chosen != null) await lesson(chosen);
                },
                icon: const Icon(Icons.menu_book_rounded),
                label: Text(s.curriculum!.units.length == 1
                    ? 'Browse lessons'
                    : 'Browse all ${s.curriculum!.units.length} units')),
            const SizedBox(height: 22),
            CampaignIslands(state: s, weekly: tab == 1, onLesson: lesson),
            if (tab == 1)
              TextButton.icon(
                  onPressed: () => setState(() => _weeks[widget.state] = null),
                  icon: const Icon(Icons.switch_account_rounded),
                  label: const Text('Switch learner or class')),
          ]);
  Widget banner(String kicker, String heading, String art, String detail) =>
      Panel(
          color: ink,
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                  Text(kicker,
                      style: const TextStyle(
                          color: yellow,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1)),
                  Text(heading,
                      style: const TextStyle(
                          fontFamily: 'Lilita',
                          color: Colors.white,
                          fontSize: 27,
                          height: 1.08)),
                  Text(detail,
                      style: const TextStyle(
                          color: Color(0xffe7deff), fontSize: 15, height: 1.25))
                ])),
            const SizedBox(width: 10),
            SvgPicture.asset('assets/art/$art.svg',
                width: MediaQuery.sizeOf(context).width < 360 ? 72 : 98,
                height: 110)
          ]));
  Future<void> _practice(BuildContext c, AppState course,
      [String? unitId]) async {
    if (course.session != null) {
      await handleActiveSession(course);
      return;
    }
    if (course.startReview(unitId: unitId)) {
      await Navigator.of(c)
          .push(MaterialPageRoute(builder: (_) => LessonScreen(state: course)));
    }
  }

  Widget review(BuildContext c, AppState s) => ListView(
          key: const PageStorageKey('review'),
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 144),
          children: [
            banner(
                'REVIEW',
                s.mistakes.isNotEmpty
                    ? 'Try again'
                    : s.dueCount > 0
                        ? 'Time to recall'
                        : 'All caught up',
                'map_think',
                s.mistakes.isEmpty
                    ? s.dueCount > 0
                        ? '${s.dueCount} due for review today'
                        : 'No mistakes to revisit.'
                    : '${s.mistakes.length} ${s.mistakes.length == 1 ? "question" : "questions"} to revisit'),
            const SizedBox(height: 22),
            Panel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                  Row(children: [
                    const Icon(Icons.history_edu_rounded,
                        size: 40, color: Color(0xff6541b8)),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(
                            s.mistakes.isEmpty
                                ? (s.dueCount > 0
                                    ? 'Scheduled review'
                                    : 'Mixed practice')
                                : 'Missed questions',
                            style: const TextStyle(
                                fontFamily: 'Lilita', fontSize: 23)))
                  ]),
                  const SizedBox(height: 14),
                  Text(s.mistakes.isNotEmpty
                      ? 'Answer correctly to clear each question from your list. Take as long as you need.'
                      : !s.canReview
                          ? 'Finish your first lesson to unlock mixed practice.'
                          : s.dueCount > 0
                              ? 'Practice up to ten questions, starting with the earliest due date.'
                              : 'Keep your skills fresh with a short round from lessons you’ve tried.'),
                  const SizedBox(height: 20),
                  FilledButton(
                      onPressed: !s.canReview ? null : () => _practice(c, s),
                      style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 54),
                          backgroundColor: menuAccent,
                          foregroundColor: Colors.white),
                      child: const Text('Start review →'))
                ])),
            const SizedBox(height: 24),
            if (s.mistakeHistory.isNotEmpty) ...[
              Panel(
                  child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.auto_stories_rounded,
                          color: menuAccent, size: 32),
                      title: const Text('Mistake notebook',
                          style: TextStyle(fontFamily: 'Lilita', fontSize: 21)),
                      subtitle: Text(
                          '${s.mistakes.length} to revisit · ${s.mistakeHistory.difference(s.mistakes).length} corrected'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () async {
                        final id = await Navigator.of(c).push<String>(
                            MaterialPageRoute(
                                builder: (_) => MistakeNotebook(state: s)));
                        if (!c.mounted || id == null) return;
                        if (s.session != null) {
                          await handleActiveSession(s);
                          return;
                        }
                        if (s.retryMistake(id)) {
                          await Navigator.of(c).push(MaterialPageRoute(
                              builder: (_) => LessonScreen(state: s)));
                        }
                      })),
              const SizedBox(height: 24),
            ],
            if (s.canReview) ...[
              caption('PRACTICE BY TOPIC'),
              const SizedBox(height: 10),
              PracticeTopics(
                  state: s,
                  onPractice: (id) => _practice(c, s, id),
                  onCheckpoint: (id) async {
                    if (s.session != null) {
                      await handleActiveSession(s);
                      return;
                    }
                    if (s.startCheckpoint(id)) {
                      await Navigator.of(c).push(MaterialPageRoute(
                          builder: (_) => LessonScreen(state: s)));
                    }
                  }),
              const SizedBox(height: 10),
            ],
            caption('HOW REVIEW WORKS'),
            const SizedBox(height: 8),
            const Text(
                'Missed questions come first. Correct answers return after 1, 3, 7, 14 and then 30 days. You can practice early without changing your schedule.')
          ]);
  Widget quests(BuildContext c) {
    final milestones = medals(s.lessons.length);
    return ListView(
        key: const PageStorageKey('quests'),
        padding: UnderBarContent.listPadding(c),
        children: [
          if (s.storageError != null) _saveWarning(),
          banner(
              'QUESTS',
              MediaQuery.sizeOf(c).width < 360
                  ? 'Your goals'
                  : 'Your achievements',
              'lesson_celebrate',
              '${milestones.where((m) => s.completedLessonIds.length >= m.goal).length} of ${milestones.length} milestones earned'),
          const SizedBox(height: 20),
          Panel(
              color: s.todayCount >= s.dailyGoal
                  ? const Color(0xffd9f6e9)
                  : const Color(0xffe7deff),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Daily spark',
                        style: TextStyle(fontSize: 24, fontFamily: "Lilita")),
                    Text('Answer ${s.dailyGoal} questions today'),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                        value: (s.todayCount / s.dailyGoal).clamp(0, 1),
                        color: purple,
                        backgroundColor: const Color(0xffcdc1f8),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8)),
                    const SizedBox(height: 8),
                    Text('${s.todayCount}/${s.dailyGoal} questions')
                  ])),
          const SizedBox(height: 24),
          caption('LAST 7 DAYS'),
          const SizedBox(height: 10),
          Panel(
              padding: const EdgeInsets.fromLTRB(8, 16, 8, 14),
              child: Column(children: [
                Row(children: [
                  for (var offset = 6; offset >= 0; offset--)
                    Expanded(child: Builder(builder: (_) {
                      final today = s.now();
                      final day =
                          DateTime(today.year, today.month, today.day - offset);
                      final count = s.countOn(day);
                      final label = const [
                        'M',
                        'T',
                        'W',
                        'T',
                        'F',
                        'S',
                        'S'
                      ][day.weekday - 1];
                      return Semantics(
                          label:
                              '${MaterialLocalizations.of(c).formatFullDate(day)}, $count questions',
                          excludeSemantics: true,
                          child: Column(children: [
                            Text(label,
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: offset == 0 ? menuAccent : ink)),
                            const SizedBox(height: 6),
                            SizedBox.square(
                                dimension: 26,
                                child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      CircularProgressIndicator(
                                          value:
                                              (count / s.dailyGoal).clamp(0, 1),
                                          strokeWidth: 3,
                                          backgroundColor:
                                              const Color(0xffe9e3f5),
                                          color: count >= s.dailyGoal
                                              ? sea
                                              : menuAccent),
                                      if (count >= s.dailyGoal)
                                        const Icon(Icons.check_rounded,
                                            size: 17, color: sea)
                                      else
                                        Text('${day.day}',
                                            style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800))
                                    ]))
                          ]));
                    }))
                ]),
                const SizedBox(height: 14),
                Text(
                    'First-try accuracy  ·  ${s.firstAttempts.isEmpty ? "No answers yet" : "${(s.accuracy * 100).round()}%"}',
                    style: const TextStyle(fontWeight: FontWeight.w700))
              ])),
          const SizedBox(height: 24),
          caption('CAMPAIGN MILESTONES'),
          const SizedBox(height: 12),
          for (final m in milestones) MedalRow(m, s.completedLessonIds.length),
          Panel(
              color: const Color(0xffffe8cb),
              child: Row(children: [
                StreakFlame(s.streak, size: 46),
                const SizedBox(width: 14),
                Expanded(
                    child: Text(
                        '${s.streak} day streak\nAnswer a question each day to keep it going.'))
              ]))
        ]);
  }

  Widget profile(BuildContext c) => ListView(
          key: const PageStorageKey('profile'),
          padding: UnderBarContent.listPadding(c),
          children: [
            if (s.storageError != null) _saveWarning(),
            banner('LEARNER', s.name, 'map_wave',
                '${s.completedLessonIds.length} of ${s.lessons.length} lessons complete'),
            const SizedBox(height: 18),
            Panel(
                padding:
                    const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
                child: Row(children: [
                  for (final (art, value, label) in [
                    ('XP', s.xp, 'XP'),
                    ('book', s.completedLessonIds.length, 'Lessons'),
                    ('Streak', s.streak, 'Day streak')
                  ])
                    Expanded(
                        child: Column(children: [
                      if (art == 'book')
                        const Icon(Icons.auto_stories_rounded,
                            color: menuAccent, size: 38)
                      else if (art == 'Streak')
                        StreakFlame(s.streak, size: 38)
                      else
                        SvgPicture.asset('assets/art/$art.svg',
                            width: 38, height: 38),
                      const SizedBox(height: 6),
                      stat('$value', label)
                    ]))
                ])),
            const SizedBox(height: 24),
            if (widget.cloudPanel != null) ...[
              widget.cloudPanel!,
              const SizedBox(height: 24),
            ],
            caption('REVIEW'),
            const SizedBox(height: 10),
            Panel(
                color: const Color(0xfff1edfc),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(children: [
                  for (final course in [
                    widget.state,
                    if (weekly != null) weekly!
                  ])
                    ListTile(
                        leading: Icon(Icons.history_edu_rounded,
                            color: course == widget.state ? menuAccent : sea,
                            size: 32),
                        title: Text(course == widget.state
                            ? 'Classic review'
                            : 'Weekly review'),
                        subtitle: Text(course.mistakes.isEmpty
                            ? course.dueCount == 0
                                ? 'Mixed practice'
                                : '${course.dueCount} due today'
                            : '${course.mistakes.length} to revisit'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.push(
                            c,
                            MaterialPageRoute(
                                builder: (ctx) => Scaffold(
                                    appBar: AppBar(title: const Text('Review')),
                                    body: ListenableBuilder(
                                        listenable: course,
                                        builder: (_, __) =>
                                            review(ctx, course))))))
                ])),
            const SizedBox(height: 24),
            caption('PREFERENCES'),
            const SizedBox(height: 10),
            Panel(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(children: [
                  ListTile(
                      leading: const Icon(Icons.edit_outlined,
                          size: 28, color: menuAccent),
                      title: const Text('Name & daily goal'),
                      subtitle: Text('${s.dailyGoal} questions per day'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: editProfile),
                  SwitchListTile(
                      title: const Text('Sound effects'),
                      secondary: const Icon(Icons.volume_up_rounded,
                          size: 28, color: menuAccent),
                      value: s.sound,
                      onChanged: (v) {
                        s.setSound(v);
                        weekly?.setSound(v);
                      })
                ])),
            const SizedBox(height: 24),
            caption('HELP'),
            const SizedBox(height: 10),
            Panel(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(children: [
                  for (final tip in [
                    (
                      'How do I resume a lesson?',
                      'Choose Save & leave during a lesson. Tap the campaign banner to resume.'
                    ),
                    (
                      'What counts toward my streak?',
                      'Answer a question each day. The first lesson you finish that day plays the streak animation.'
                    ),
                    (
                      'How can I practice a topic?',
                      'Open Classic review or Weekly review above. Pick a topic to revisit missed questions first. Review keeps your original score and earns no extra XP.'
                    ),
                    (
                      'How do I reduce motion?',
                      'Use Reduce Motion in your phone’s accessibility settings. You can also turn off sound effects here.'
                    )
                  ])
                    ExpansionTile(
                        key: PageStorageKey('help-${tip.$1}'),
                        title: Text(tip.$1),
                        childrenPadding:
                            const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        children: [Text(tip.$2)])
                ])),
            const SizedBox(height: 24),
            caption('YOUR DATA'),
            const SizedBox(height: 10),
            Panel(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(children: [
                  ListTile(
                      leading: const Icon(Icons.info_outline,
                          size: 28, color: menuAccent),
                      title: Text(widget.cloudPanel != null
                          ? "Private Classic progress"
                          : s.temporary
                              ? 'Temporary preview'
                              : 'Your progress stays with you'),
                      subtitle: Text(widget.cloudPanel != null
                          ? "Classic progress and settings sync to your account. Weekly previews and Lab changes stay separate. Restoring or resetting replaces your Classic progress."
                          : s.temporary
                              ? 'Lab practice lasts for this session. Back up Classic progress before closing the app.'
                              : 'Saved on this device. Closing the app keeps completed lessons and your current practice session. Clearing browser/app data removes this progress.')),
                  const Divider(),
                  ListTile(
                      leading: const Icon(Icons.save_alt,
                          size: 28, color: menuAccent),
                      title: const Text('Back up progress'),
                      subtitle: const Text(
                          'Copy a portable save to keep somewhere safe'),
                      onTap: exportProgress),
                  ListTile(
                      leading: const Icon(Icons.restore,
                          size: 28, color: menuAccent),
                      title: const Text('Restore a backup'),
                      subtitle: const Text(
                          'Replace Classic progress from a saved backup'),
                      onTap: importProgress),
                  const Divider(),
                  ListTile(
                      leading: const Icon(Icons.restart_alt,
                          size: 28, color: Colors.deepOrange),
                      title: const Text('Reset learning progress'),
                      subtitle: const Text('Start the campaign again'),
                      onTap: reset)
                ])),
            const SizedBox(height: 26),
            const Text(
                'PlayToCode · Spark Foundry\nC++ practice for curious beginners.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54))
          ]);
  Widget stat(String value, String label) => Column(children: [
        Text(value, style: const TextStyle(fontFamily: 'Lilita', fontSize: 27)),
        Text(label)
      ]);
  Future<void> handleActiveSession([AppState? target]) async {
    final s = target ?? this.s;
    final action = await showDialog<String>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('You have unfinished practice'),
                content: const Text(
                    'Resume where you left off, or discard that session before choosing another lesson.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, 'discard'),
                      child: const Text('Discard session')),
                  FilledButton(
                      onPressed: () => Navigator.pop(c, 'resume'),
                      child: const Text('Resume'))
                ]));
    if (!mounted) return;
    if (action == 'resume' && mounted)
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => LessonScreen(state: s)));
    if (action == 'discard') s.abandonSession();
  }

  Future<void> exportProgress() async {
    final backup = s.exportBackup();
    await settledDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Your progress backup'),
                content: SizedBox(
                    width: 500,
                    height: 220,
                    child:
                        SingleChildScrollView(child: SelectableText(backup))),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Close')),
                  FilledButton(
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: backup));
                        if (c.mounted && mounted) {
                          Navigator.pop(c);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text(
                                  'Backup copied. Save it in a text file for safekeeping.')));
                        }
                      },
                      child: const Text('Copy backup'))
                ]));
  }

  Future<void> importProgress() async {
    final field = TextEditingController();
    String? error;
    await settledDialog<void>(
        context: context,
        builder: (c) => StatefulBuilder(
            builder: (c, update) => AlertDialog(
                    title: const Text('Restore progress'),
                    content: SizedBox(
                        width: 500,
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          const Text(
                              'This replaces your current progress. Copy a backup first if you want to keep it.'),
                          const SizedBox(height: 14),
                          TextField(
                              controller: field,
                              minLines: 4,
                              maxLines: 8,
                              decoration: InputDecoration(
                                  labelText: 'Paste backup JSON',
                                  errorText: error,
                                  border: const OutlineInputBorder()))
                        ])),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () {
                            if (s.importBackup(field.text)) {
                              Navigator.pop(c);
                            } else {
                              update(() => error =
                                  'This backup is invalid. Your progress was not changed.');
                            }
                          },
                          child: const Text('Restore backup'))
                    ])));
    field.dispose();
  }

  Future<void> editProfile() async {
    final field = TextEditingController(text: s.name);
    var g = s.dailyGoal;
    await settledDialog<void>(
        context: context,
        builder: (c) => StatefulBuilder(
            builder: (c, update) => AlertDialog(
                    title: const Text('Make it yours'),
                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                      TextField(
                          controller: field,
                          maxLength: 25,
                          decoration: const InputDecoration(labelText: 'Name')),
                      Wrap(
                          spacing: 5,
                          children: [5, 10, 15]
                              .map((n) => ChoiceChip(
                                  label: Text('$n / day'),
                                  selected: g == n,
                                  onSelected: (_) => update(() => g = n)))
                              .toList())
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('Cancel')),
                      FilledButton(
                          onPressed: () {
                            s.updateProfile(
                                field.text.trim().isEmpty
                                    ? 'Coder'
                                    : field.text.trim(),
                                g);
                            Navigator.pop(c);
                          },
                          child: const Text('Save'))
                    ])));
    field.dispose();
  }

  Future<void> reset() async {
    final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Start again?'),
                content: const Text(
                    'This removes your lessons, XP, streak and current session from this device. It cannot be undone.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Keep my progress')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Reset everything'))
                ]));
    if (yes == true) s.resetProgress();
  }
}
