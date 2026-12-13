import 'package:playtocode/widgets/streak_flame.dart';
import 'widgets/medals.dart';
import 'widgets/streak_burst.dart';
import 'services/lesson_effects.dart';
// Developer entry point only. The learner app never imports this file.
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dev/lab.dart';
import 'main.dart' show Foundry, Welcome, playToCodeTheme, ink, yellow;
import 'screens/lesson_screen.dart';
import 'services/app_state.dart';

const labVersion = '1.0.20+21';

Future<void> main() async {
  // Use AOT on a physical phone so Home Screen launches need no debugger.
  const localProfile = kProfileMode && bool.fromEnvironment('LOCAL_LAB');
  if (!kDebugMode && !localProfile) {
    throw UnsupportedError('Use debug or an explicit local Lab profile build');
  }
  WidgetsFlutterBinding.ensureInitialized();
  LessonEffects.audioEnabled = true;
  final lab = Lab(await rootBundle.loadString('assets/content/classic.json'));
  LessonEffects.soundOn = () => lab.state.sound;
  runApp(DeveloperApp(lab));
}

class DeveloperApp extends StatelessWidget {
  const DeveloperApp(this.lab, {super.key});
  final Lab lab;
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PlayToCode Lab',
      theme: playToCodeTheme(),
      home: Desk(lab));
}

class Desk extends StatefulWidget {
  const Desk(this.lab, {super.key});
  final Lab lab;
  @override
  State<Desk> createState() => _DeskState();
}

class _DeskState extends State<Desk> {
  Lab get lab => widget.lab;
  AppState get s => lab.state;
  int tab = 0;
  String search = '', kind = 'All';
  double scale = 1, width = 0;
  bool motion = false,
      bold = false,
      contrast = false,
      rtl = false,
      performance = false;
  final searchBox = TextEditingController();
  @override
  void dispose() {
    searchBox.dispose();
    super.dispose();
  }

  void toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(message), duration: const Duration(seconds: 2)));
  }

  void run(String label, VoidCallback fn, {bool checkpoint = true}) {
    if (checkpoint) lab.save('Undo');
    try {
      fn();
      lab.log(label);
    } catch (e) {
      toast(e.toString());
    }
    setState(() {});
  }

  Future<void> preview({bool lesson = false}) async {
    final before = s.exportBackup();
    lab.save('Preview');
    lab.log(lesson ? 'Preview lesson' : 'Preview learner');
    await Navigator.push<void>(
        context,
        MaterialPageRoute(
            builder: (_) => Scaffold(
                backgroundColor: ink,
                body: SafeArea(
                    child: Column(children: [
                  Row(children: [
                    TextButton.icon(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('Back to Lab'),
                        style: TextButton.styleFrom(foregroundColor: yellow)),
                    Expanded(
                        child: Text('Sandbox · ${scale}×',
                            textAlign: TextAlign.end,
                            style: const TextStyle(color: Colors.white))),
                    const SizedBox(width: 16),
                  ]),
                  Expanded(
                      child: Center(
                          child: ConstrainedBox(
                              constraints: BoxConstraints(
                                  maxWidth:
                                      width == 0 ? double.infinity : width),
                              child: LayoutBuilder(
                                  builder: (c, box) => MediaQuery(
                                      data: MediaQuery.of(c).copyWith(
                                          size: box.biggest,
                                          textScaler: TextScaler.linear(scale),
                                          disableAnimations: motion,
                                          boldText: bold,
                                          highContrast: contrast),
                                      child: Directionality(
                                          textDirection: rtl
                                              ? TextDirection.rtl
                                              : TextDirection.ltr,
                                          child: Stack(children: [
                                            Navigator(
                                                onGenerateInitialRoutes: (_,
                                                        __) =>
                                                    [
                                                      MaterialPageRoute<void>(
                                                          builder: (_) =>
                                                              ListenableBuilder(
                                                                  listenable: s,
                                                                  builder: (_, __) => s
                                                                          .onboarded
                                                                      ? Foundry(
                                                                          state:
                                                                              s)
                                                                      : Welcome(
                                                                          state:
                                                                              s))),
                                                      if (lesson)
                                                        MaterialPageRoute<void>(
                                                            builder: (_) =>
                                                                LessonScreen(
                                                                    state: s))
                                                    ]),
                                            if (performance)
                                              IgnorePointer(
                                                  child: PerformanceOverlay
                                                      .allEnabled()),
                                          ]))))))),
                ])))));
    if (before != s.exportBackup())
      lab.checkpoints['Undo'] = lab.checkpoints['Preview']!;
    if (mounted) setState(() {});
  }

  Widget section(String title, List<Widget> children) => Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: ink, width: 1.4)),
          child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    ...children
                  ]))));
  Widget group(List<Widget> children) =>
      Wrap(spacing: 8, runSpacing: 10, children: children);
  Widget action(String name, VoidCallback? f) => OutlinedButton(
      style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 14)),
      onPressed: f,
      child: Text(name));
  Widget advance(String label, VoidCallback fn) => edit(label, () {
        fn();
        final result = s.lastResult;
        if (result != null) localLessonFeedback(context, s, result);
      });

  Widget edit(String name, VoidCallback fn) =>
      action(name, () => run(name, fn));
  Widget toggle(String name, bool value, ValueChanged<bool> f) =>
      SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(name),
          value: value,
          onChanged: (v) => setState(() => f(v)));

  Future<void> input(String label, String initial, void Function(String) apply,
      {bool json = false, bool numeric = false}) async {
    final value = await showDialog<String>(
        context: context,
        builder: (_) => _Editor(label, initial, json: json, numeric: numeric));
    if (value != null && mounted) run(label, () => apply(value));
  }

  void number(String label, int n, ValueChanged<int> apply) =>
      input(label, '$n', (text) {
        final v = int.tryParse(text);
        if (v == null || v < 0 || v > 9999999)
          throw const FormatException('Enter 0 to 9999999');
        apply(v);
        s.retrySave();
      }, numeric: true);

  Widget profile() => Column(children: [
        section('Learner presets', [
          const Text(
              'Presets replace sandbox progress. Undo restores the previous state.'),
          group([
            edit('First launch', () {
              lab.loadCourse(lab.courseJson);
              s.onboarded = false;
            }),
            edit('New learner', () => lab.loadCourse(lab.courseJson)),
            edit('Halfway', () {
              lab.progress(s.lessons.length ~/ 2);
              lab.activity(7, 6);
            }),
            edit('Final lesson', () {
              lab.progress(s.lessons.length - 1);
              lab.activity(30, 10);
            }),
            edit('Complete all', () {
              lab.progress(s.lessons.length);
              lab.activity(100, 15);
            }),
            edit('Review queue', () {
              lab.progress(3);
              lab.seedMistakes(8);
              lab.activity(2, 8);
            }),
            edit('Stress test', () {
              lab.progress(s.lessons.length);
              s.name = 'Alexandria Montgomery the Third';
              s.xp = 9999999;
              lab.activity(365, 999);
            }),
          ]),
          FilledButton.icon(
              onPressed: () => preview(),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(s.onboarded ? 'Open campaign' : 'Open onboarding')),
        ]),
        section('Profile & rewards', [
          Text(
              '${s.name} · ${s.xp} XP · ${s.completedLessonIds.length} of ${s.lessons.length} lessons'),
          group([
            action(
                'Rename',
                () => input('Learner name', s.name,
                    (v) => s.updateProfile(v, s.dailyGoal))),
            action('Set XP',
                () => number('Experience points', s.xp, (n) => s.xp = n)),
            edit('+40 XP', () {
              s.xp += 40;
              s.retrySave();
            }),
            edit('Sync XP to lessons', () {
              s.xp = s.completedLessonIds.length * 40;
              s.retrySave();
            }),
            action(
                'Set lesson count',
                () => number('Completed lessons', s.completedLessonIds.length,
                        (n) {
                      if (n > s.lessons.length)
                        throw RangeError.range(n, 0, s.lessons.length);
                      s.abandonSession();
                      s.completedLessonIds
                        ..clear()
                        ..addAll(s.lessons.take(n).map((l) => l.id));
                    })),
            edit('Reset progress', s.resetProgress),
          ]),
          toggle('Onboarding complete', s.onboarded, (v) {
            s.onboarded = v;
            s.retrySave();
          }),
          toggle('Sound', s.sound, s.setSound),
        ]),
        section('Streak & daily goal', [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final n in StreakFlame.milestones)
              Tooltip(
                  message: 'Preview day $n',
                  child: InkWell(
                      onTap: () =>
                          celebrateStreak(context, n - 1, n, sound: s.sound),
                      child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [StreakFlame(n, size: 42), Text('$n d')])))
          ]),
          Text(
              '${lab.now().toIso8601String().substring(0, 10)} · ${s.streak} days · ${s.todayCount}/${s.dailyGoal} today'),
          group([
            for (final n in [5, 10, 15])
              ChoiceChip(
                  label: Text('$n / day'),
                  selected: n == s.dailyGoal,
                  onSelected: (_) =>
                      run('Goal $n', () => s.updateProfile(s.name, n)))
          ]),
          group([
            for (final n in [1, 3, 7, 30, 50, 100, 365])
              edit('$n d', () => lab.activity(n, 1)),
            edit('Clear history', () => lab.activity(0, 0)),
            edit('One short', () => lab.activity(s.streak, s.dailyGoal - 1)),
            edit('Goal met', () => lab.activity(s.streak, s.dailyGoal)),
            edit('Yesterday', () {
              lab.days--;
            }),
            edit('Tomorrow', () {
              lab.days++;
            }),
            edit('Skip a week', () {
              lab.days += 7;
            }),
            edit('Real date', () {
              lab.days = 0;
            }),
          ]),
          const Text(
              'Streak and goal presets regenerate daily counts. Date controls move only the sandbox clock.'),
        ]),
      ]);

  String answer(Question q) => q.solution;

  Widget course() {
    final query = search.trim().toLowerCase();
    final units = s.curriculum!.units;
    final matches = <Widget>[];
    for (final (i, u) in units.indexed) {
      for (final l in u.lessons) {
        final questions = l.questions.indexed.where((e) {
          final q = e.$2;
          return (kind == 'All' ||
                  kind == q.type ||
                  (kind == 'Missed' && s.mistakes.contains(q.id))) &&
              [
                u.title,
                l.id,
                l.title,
                ...l.concepts,
                q.id,
                q.prompt,
                q.code ?? '',
                ...q.options
              ].join(' ').toLowerCase().contains(query);
        }).toList();
        if (questions.isEmpty) continue;
        matches.add(ExpansionTile(
            key: ValueKey(l.id),
            tilePadding: EdgeInsets.zero,
            title: Text(l.title,
                style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(
                'Unit ${i + 1} · ${u.title} · ${questions.length} questions'),
            children: [
              SelectableText(l.intro),
              const SizedBox(height: 12),
              code(l.example),
              group([
                action('Play lesson', () {
                  run('Start lesson', () => lab.jump(l, 0));
                  preview(lesson: true);
                }),
                edit('Unlock through here', () {
                  s.completedLessonIds.addAll(s.lessons
                      .takeWhile((item) => item != l)
                      .map((item) => item.id));
                  s.retrySave();
                }),
              ]),
              for (final (index, q) in questions)
                ExpansionTile(
                    key: ValueKey(q.id),
                    title: Text('${index + 1}. ${q.prompt}'),
                    subtitle: Text('${q.type} · ${q.id}'),
                    tilePadding: EdgeInsets.zero,
                    children: [
                      if (q.code != null) code(q.code!),
                      SelectableText(
                          'Hint · ${q.hint}\n\nKey · ${answer(q)}\n\n${q.explanation}'),
                      const SizedBox(height: 10),
                      group([
                        action('Play question', () {
                          run('Jump to ${q.id}', () => lab.jump(l, index));
                          preview(lesson: true);
                        }),
                        edit(
                            s.mistakes.contains(q.id)
                                ? 'Unflag'
                                : 'Flag for review', () {
                          if (!s.mistakes.remove(q.id)) s.mistakes.add(q.id);
                          s.retrySave();
                        }),
                        action('Copy ID', () => copy(q.id)),
                      ]),
                      const SizedBox(height: 12)
                    ]),
            ]));
      }
    }
    return section('Campaign explorer', [
      TextField(
          controller: searchBox,
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Title, concept, ID or code'),
          onChanged: (v) => setState(() => search = v)),
      group([
        for (final t in [
          'All',
          'choice',
          'output',
          'blank',
          'order',
          'typed',
          'blocks',
          'Missed'
        ])
          ChoiceChip(
              label: Text(t),
              selected: t == kind,
              onSelected: (_) => setState(() => kind = t))
      ]),
      Text(
          '${matches.length} lessons · Jumping replaces the active session and grades preceding questions as correct.'),
      ...matches,
    ]);
  }

  Widget code(String text) => Container(
      padding: const EdgeInsets.all(14),
      width: double.infinity,
      decoration:
          BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14)),
      child: SelectableText(text,
          style: const TextStyle(
              fontFamily: 'JetBrains Mono',
              color: Colors.white,
              fontSize: 13)));

  Widget sessions() {
    final q = s.currentQuestion;
    final session = s.session;
    final r = s.lastResult;
    return Column(children: [
      section('Active session', [
        if (q == null)
          const Text(
              'Choose a lesson in Explore or start a practice round below.'),
        if (q != null && session != null) ...[
          Text(
              '${session.lessonId ?? "Review"} · ${session.index + 1}/${session.questionIds.length} · ${session.correctCount} correct'),
          Text(q.prompt),
          if (q.code != null) code(q.code!),
          ExpansionTile(
              title: const Text('Reveal answer'),
              children: [code(answer(q)), Text(q.explanation)]),
          if (session.checked) Text(s.isCorrect ? 'Correct' : 'Incorrect'),
          group([
            if (!session.checked) ...[
              edit('Grade correct', () => lab.grade(true)),
              edit('Grade wrong', () => lab.grade(false)),
            ] else
              advance('Next', s.nextQuestion),
            advance('Finish correct', () => lab.finish(correct: true)),
            advance('Finish wrong', () => lab.finish(correct: false)),
            edit('Discard', s.abandonSession),
          ]),
        ],
        if (r != null)
          Text(
              'Last result · ${r.correct}/${r.total} · +${r.xpEarned} XP · ${r.seconds}s'),
        if (q != null || r != null)
          FilledButton(
              onPressed: () => preview(lesson: true),
              child: Text(q == null ? 'View scorecard' : 'Resume in app')),
        if (q == null)
          edit(
              'Start next lesson',
              () => lab.jump(
                  s.lessons
                          .where((l) => !s.completedLessonIds.contains(l.id))
                          .firstOrNull ??
                      s.lessons.first,
                  0)),
      ]),
      section('Review & accuracy', [
        Text(
            '${s.mistakes.length} mistakes · ${s.firstAttempts.length} attempts · ${(s.accuracy * 100).round()}% first try'),
        group([
          for (final n in [1, 5, 12])
            edit('Seed $n', () => lab.seedMistakes(n)),
          edit('Clear mistakes', () => lab.seedMistakes(0)),
          edit('Clear attempts', () {
            s.firstAttempts.clear();
            s.retrySave();
          }),
          action(
              'Start review',
              session == null && s.canReview
                  ? () => run('Review', s.startReview)
                  : null),
        ]),
      ]),
    ]);
  }

  Future<void> copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) toast('Copied to clipboard');
  }

  void report(String title, String content) {
    showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
                title: Text(title),
                content: SingleChildScrollView(child: SelectableText(content)),
                actions: [
                  TextButton(
                      onPressed: () => copy(content),
                      child: const Text('Copy')),
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Close'))
                ]));
  }

  Future<void> sweep() async {
    final test = Lab(lab.courseJson);
    try {
      for (final l in test.state.lessons) {
        if (!test.state.startLesson(l)) throw StateError('Locked ${l.id}');
        test.finish(correct: true);
        final restored = AppState.inMemory(test.state.curriculum!);
        if (!restored.importBackup(test.state.exportBackup()))
          throw StateError('Restore failed at ${l.id}');
        test.state = restored;
        await Future<void>.delayed(Duration.zero);
      }
      if (!mounted) return;
      if (test.state.progress != 1 ||
          test.state.accuracy != 1 ||
          test.state.xp != 40 * test.state.lessons.length)
        throw StateError('Unexpected completion, accuracy or XP');
      report('Campaign passed',
          '${test.state.lessons.length} lessons · ${test.state.firstAttempts.length} questions · ${test.state.xp} XP\n\nChecked unlocks, grading and backup restore after every lesson. Your sandbox is unchanged.');
    } catch (e) {
      if (mounted) report('Campaign failed', e.toString());
    }
  }

  Widget tools() {
    final questions = s.curriculum!.questionById.values;
    return Column(children: [
      section('Celebrations', [
        action('Play all celebrations', () {
          celebrateStreak(context, s.streak, s.streak + 1, sound: s.sound);
          playMedals(context, [
            ...medals(s.lessons.length),
            streakMedal,
            dailyMedal,
            perfectMedal
          ]);
        }),
        group([
          for (final m in [
            ...medals(s.lessons.length),
            streakMedal,
            dailyMedal,
            perfectMedal
          ])
            action(m.name, () => playMedals(context, [m]))
        ])
      ]),
      section('Sound & touch', [
        toggle('Sound effects', s.sound, s.setSound),
        const Text(
            'Preview a cue and its haptic without changing your progress.'),
        group([
          for (final cue in Cue.values)
            action(cue.name, () {
              if (cue == Cue.streak) {
                celebrateStreak(context, s.streak, s.streak + 1,
                    sound: s.sound);
              } else {
                LessonEffects.play(cue, sound: s.sound);
              }
            })
        ])
      ]),
      section('Preview settings', [
        const Text('Maximum width in logical pixels'),
        group([
          for (final n in [0, 320, 390, 430, 768])
            ChoiceChip(
                label: Text(n == 0 ? 'Auto' : '$n'),
                selected: width == n,
                onSelected: (_) => setState(() => width = n.toDouble()))
        ]),
        Text('Text size · ${(scale * 100).round()}%'),
        Slider(
            min: .8,
            max: 2,
            divisions: 12,
            value: scale,
            onChanged: (n) => setState(() => scale = n)),
        toggle('Bold text', bold, (v) => bold = v),
        toggle('High contrast', contrast, (v) => contrast = v),
        toggle('Reduce motion', motion, (v) => motion = v),
        toggle('Right to left', rtl, (v) => rtl = v),
        toggle('Frame timing overlay', performance, (v) => performance = v),
        action(
            'Reset display',
            () => setState(() {
                  width = 0;
                  scale = 1;
                  motion = bold = contrast = rtl = performance = false;
                })),
        FilledButton(
            onPressed: () => preview(lesson: s.session != null),
            child: const Text('Open preview')),
      ]),
      section('Check curriculum', [
        Text(
            '${s.curriculum!.units.length} units · ${s.lessons.length} lessons · ${questions.length} questions'),
        for (final t in [
          'choice',
          'blank',
          'order',
          'output',
          'typed',
          'blocks'
        ])
          Text('$t · ${questions.where((q) => q.type == t).length}'),
        group([
          action('Check answer keys', () {
            final issues = lab.audit();
            report(
                'Structural checks',
                issues.isEmpty
                    ? 'All ${questions.length} questions passed. C++ semantics require separate review.'
                    : issues.join('\n'));
          }),
          action('Simulate full run', sweep),
          action('Copy course JSON', () => copy(lab.courseJson)),
          action(
              'Load draft',
              () => input('Paste curriculum JSON', '', lab.loadCourse,
                  json: true)),
          edit('Restore bundled course', () => lab.loadCourse(lab.bundled)),
        ]),
        const Text(
            'Loading a course starts a fresh sandbox. Drafts are never sent to the server.'),
      ]),
      section('Snapshots & backups', [
        const Text(
            'Snapshots include the course, date offset and learner save. Closing the app clears them. Copy JSON to keep a backup.'),
        for (final slot in ['A', 'B', 'C'])
          group([
            action(
                'Save $slot',
                () => run('Snapshot $slot', () => lab.save(slot),
                    checkpoint: false)),
            action(
                'Load $slot',
                lab.checkpoints.containsKey(slot)
                    ? () => run('Load $slot', () => lab.restore(slot))
                    : null),
          ]),
        group([
          action(
              'View save',
              () => report('Learner JSON',
                  const JsonEncoder.withIndent('  ').convert(s.toJson()))),
          action('Copy save', () => copy(s.exportBackup())),
          action(
              'Import save',
              () => input('Paste learner JSON', '', (v) {
                    if (!s.importBackup(v))
                      throw const FormatException('Invalid learner save');
                  }, json: true)),
          edit('Test save warning', () {
            s.storageError = 'Simulated save failure. Retry to clear.';
          }),
          edit('Retry save', s.retrySave),
        ]),
      ]),
      section('Diagnostics', [
        Text(
            '${kProfileMode ? 'Profile' : 'Debug'} · ${kIsWeb ? "web" : defaultTargetPlatform.name} · ${MediaQuery.sizeOf(context).width.round()} × ${MediaQuery.sizeOf(context).height.round()}'),
        group([
          action('Action log',
              () => report('Recent actions', lab.events.join('\n'))),
          action('Clear log', () => setState(lab.events.clear)),
          action(
              'Copy report',
              () => copy(jsonEncode({
                    'course': s.curriculum!.id,
                    'lessons': s.lessons.length,
                    'questions': questions.length,
                    'question': s.currentQuestion?.id,
                    'progress': s.progress,
                    'session': s.session?.lessonId,
                    'issues': lab.audit(),
                    'log': lab.events
                  }))),
        ]),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            backgroundColor: ink,
            foregroundColor: Colors.white,
            toolbarHeight: 72,
            title: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PlayToCode Lab',
                      style: TextStyle(
                          fontFamily: 'Lilita',
                          color: Colors.white,
                          fontSize: 22)),
                  Text('v$labVersion',
                      style: TextStyle(
                          color: yellow,
                          fontSize: 14,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            actions: [
              IconButton(
                  tooltip: 'Undo',
                  onPressed: lab.checkpoints.containsKey('Undo')
                      ? () => run('Undo', () {
                            lab.restore('Undo');
                            lab.checkpoints.remove('Undo');
                          }, checkpoint: false)
                      : null,
                  disabledColor: Colors.white38,
                  icon: const Icon(Icons.undo_rounded)),
              IconButton(
                  tooltip: 'Preview',
                  onPressed: () => preview(lesson: s.session != null),
                  icon: const Icon(Icons.play_circle_fill_rounded,
                      color: yellow, size: 32)),
            ]),
        body: SafeArea(
            child: Center(
                child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 740),
                    child: ListView(
                        key: ValueKey(tab),
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                        children: [
                          Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(children: [
                                const Icon(Icons.science_rounded, color: ink),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(
                                        'In memory · ${s.xp} XP · ${s.streak} day streak',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800))),
                              ])),
                          switch (tab) {
                            0 => profile(),
                            1 => course(),
                            2 => sessions(),
                            _ => tools()
                          },
                          section('What’s new · v$labVersion', const [
                            Text('• Softer map edges and a new jump button.'),
                            Text(
                                '• Match bays, units and lesson numbers in Browse.'),
                            Text('• 17 typed blanks and 6 code block puzzles.'),
                            Text(
                                '• Six streak flames and email verification status.'),
                          ]),
                        ])))),
        bottomNavigationBar: Theme(
            data: Theme.of(context)
                .copyWith(splashFactory: InkRipple.splashFactory),
            child: NavigationBar(
                selectedIndex: tab,
                onDestinationSelected: (i) => setState(() => tab = i),
                destinations: const [
                  NavigationDestination(
                      icon: Icon(Icons.person_rounded), label: 'Learner'),
                  NavigationDestination(
                      icon: Icon(Icons.menu_book_rounded), label: 'Explore'),
                  NavigationDestination(
                      icon: Icon(Icons.sports_esports_rounded),
                      label: 'Session'),
                  NavigationDestination(
                      icon: Icon(Icons.tune_rounded), label: 'Tools'),
                ])),
      );
}

class _Editor extends StatefulWidget {
  final String label, initial;
  final bool json, numeric;
  const _Editor(this.label, this.initial,
      {required this.json, required this.numeric});
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final controller = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          title: Text(widget.label),
          scrollable: true,
          content: TextField(
              controller: controller,
              autofocus: true,
              maxLines: widget.json ? 6 : 1,
              autocorrect: false,
              keyboardType: widget.numeric ? TextInputType.number : null),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: const Text('Apply')),
          ]);
}
