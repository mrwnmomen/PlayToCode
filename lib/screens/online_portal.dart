import 'package:playtocode/widgets/verify_email.dart';
import '../widgets/current_lesson_jump.dart';
import '../widgets/order_editor.dart';
import '../widgets/block_program.dart';
import '../widgets/weekly.dart';
import '../widgets/glass_navigation.dart';
import 'lesson_intro_screen.dart';
import '../widgets/code_example.dart';
import '../widgets/question_heading.dart';
import '../widgets/break_sheet.dart';
import '../widgets/answer_feedback.dart';
import '../widgets/streak_burst.dart';
import '../services/lesson_effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:async';
import '../services/cloud_service.dart';
import '../services/app_state.dart' as local;
import '../widgets/campaign_islands.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnlinePortal extends StatefulWidget {
  const OnlinePortal({super.key});
  @override
  State<OnlinePortal> createState() => _OnlinePortalState();
}

class _OnlinePortalState extends State<OnlinePortal> {
  final cloud = CloudService();
  bool loaded = false;
  @override
  void initState() {
    super.initState();
    LessonEffects.soundOn = () => cloud.profile?['sound'] != false;
    cloud.initialize().whenComplete(() {
      if (mounted) setState(() => loaded = true);
    });
  }

  @override
  void dispose() {
    cloud.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => !loaded
      ? const Scaffold(body: Center(child: CircularProgressIndicator()))
      : ListenableBuilder(
          listenable: cloud,
          builder: (_, __) => cloud.initializationError != null
              ? Scaffold(
                  body: Center(
                      child: Padding(
                          padding: const EdgeInsets.all(24),
                          child:
                              Column(mainAxisSize: MainAxisSize.min, children: [
                            Text(
                                'Could not connect: ${cloud.initializationError}'),
                            const SizedBox(height: 16),
                            FilledButton(
                                onPressed: () async {
                                  setState(() => loaded = false);
                                  await cloud.initialize();
                                  if (mounted) setState(() => loaded = true);
                                },
                                child: const Text('Try again')),
                          ]))))
              : cloud.profile == null
                  ? AccountScreen(cloud: cloud)
                  : LearningHome(cloud: cloud));
}

class AccountScreen extends StatefulWidget {
  final CloudService cloud;
  final VoidCallback? openLab;
  const AccountScreen({super.key, required this.cloud, this.openLab});
  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController(),
      password = TextEditingController(),
      name = TextEditingController();
  bool register = false, busy = false;
  String? error;
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    name.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!form.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (register) {
        await widget.cloud.register(name.text, email.text, password.text);
      } else {
        await widget.cloud.signIn(email.text, password.text);
      }
    } catch (e) {
      if (mounted) setState(() => error = CloudService.explain(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
      body: SafeArea(
          child: Center(
              child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Form(
                          key: form,
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const Icon(Icons.code_rounded,
                                    size: 74, color: Color(0xff7958ed)),
                                const Text('PlayToCode',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontFamily: 'Lilita', fontSize: 36)),
                                const SizedBox(height: 12),
                                Text(
                                    register
                                        ? 'Your C++ adventure starts here.'
                                        : 'Welcome back to your coding adventure.',
                                    textAlign: TextAlign.center),
                                const SizedBox(height: 28),
                                if (register)
                                  TextFormField(
                                      controller: name,
                                      decoration: const InputDecoration(
                                          labelText: 'Display name'),
                                      maxLength: 30,
                                      validator: (v) => v!.trim().isEmpty
                                          ? 'Enter your name'
                                          : null),
                                TextFormField(
                                    controller: email,
                                    keyboardType: TextInputType.emailAddress,
                                    autofillHints: const [AutofillHints.email],
                                    decoration: const InputDecoration(
                                        labelText: 'Email'),
                                    validator: (v) => v != null &&
                                            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                                .hasMatch(v)
                                        ? null
                                        : 'Enter a valid email'),
                                TextFormField(
                                    controller: password,
                                    obscureText: true,
                                    autofillHints: [
                                      register
                                          ? AutofillHints.newPassword
                                          : AutofillHints.password
                                    ],
                                    decoration: const InputDecoration(
                                        labelText: 'Password'),
                                    validator: (v) => v != null && v.length >= 8
                                        ? null
                                        : 'Use at least 8 characters',
                                    onFieldSubmitted: (_) =>
                                        busy ? null : submit()),
                                const SizedBox(height: 20),
                                if (error != null)
                                  Text(error!,
                                      style:
                                          const TextStyle(color: Colors.red)),
                                FilledButton(
                                    onPressed: busy ? null : submit,
                                    child: Text(busy
                                        ? 'Connecting…'
                                        : register
                                            ? 'Create account'
                                            : 'Sign in')),
                                TextButton(
                                    onPressed: busy
                                        ? null
                                        : () => setState(
                                            () => register = !register),
                                    child: Text(register
                                        ? 'Already a member? Sign in'
                                        : 'New here? Create an account')),
                                TextButton(
                                    onPressed: busy
                                        ? null
                                        : () async {
                                            if (email.text.trim().isEmpty) {
                                              setState(() => error =
                                                  'Enter your email first.');
                                              return;
                                            }
                                            try {
                                              await widget.cloud.auth
                                                  .sendPasswordResetEmail(
                                                      email: email.text.trim());
                                              if (mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(const SnackBar(
                                                        content: Text(
                                                            'Password reset requested. Check your inbox.')));
                                              }
                                            } catch (e) {
                                              if (!mounted) return;
                                              setState(() => error =
                                                  CloudService.explain(e));
                                            }
                                          },
                                    child: const Text('Forgot password?')),
                                if (widget.openLab != null)
                                  OutlinedButton.icon(
                                      onPressed: busy ? null : widget.openLab,
                                      icon: const Icon(Icons.science_rounded),
                                      label: const Text('Open Lab'))
                              ])))))));
}

class LearningHome extends StatefulWidget {
  final CloudService cloud;
  final bool weeklyOnly;
  const LearningHome({super.key, required this.cloud, this.weeklyOnly = false});
  @override
  State<LearningHome> createState() => _LearningHomeState();
}

class _LearningHomeState extends State<LearningHome> {
  int tab = 0;
  Map<String, dynamic>? reviewPlan;
  Future<void> loadPractice() async {
    final plan = await cloud.call('/review') as Map<String, dynamic>;
    if (mounted) setState(() => reviewPlan = plan);
  }

  bool loading = true;
  String? error;
  Map<String, dynamic>? classic, league;
  List<dynamic> classes = [];
  String? selectedClass;
  List<dynamic> weeks = [];
  Map<String, dynamic>? weekly;
  String? selectedCampaign;
  CloudService get cloud => widget.cloud;
  Map<String, dynamic> get p => cloud.profile!;
  String get learnerView => p['role'] == 'instructor' ? '?view=learner' : '';
  @override
  void initState() {
    super.initState();
    if (widget.weeklyOnly) tab = 1;
    reload();
  }

  Future<void> action(Future<void> Function() fn) async {
    try {
      await fn();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(CloudService.explain(e))));
      }
    }
  }

  Future<void> reload() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final results = await Future.wait([
        if (!widget.weeklyOnly) cloud.call('/classic'),
        cloud.call('/classes$learnerView'),
        if (!widget.weeklyOnly) cloud.call('/league')
      ]);
      await cloud.refresh();
      if (mounted) {
        setState(() {
          if (!widget.weeklyOnly) classic = results[0] as Map<String, dynamic>;
          classes = results[widget.weeklyOnly ? 0 : 1] as List;
          if (!widget.weeklyOnly) league = results[2] as Map<String, dynamic>;
        });
        if (tab == 4) await action(loadPractice);
        if (tab == 1 && classes.isNotEmpty && !joining)
          await selectLobby(classes.any((v) => v['id'] == selectedClass)
              ? selectedClass!
              : classes.first['id']);
      }
    } catch (e) {
      if (mounted) setState(() => error = CloudService.explain(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<String?> ask(String title, {String initial = ''}) =>
      showDialog<String>(
          context: context,
          builder: (_) => _TextPromptDialog(title: title, initial: initial));

  @override
  Widget build(BuildContext c) {
    if (widget.weeklyOnly) return content(c, foam);
    final theme = p['theme'];
    final bg = tab == 1
        ? foam
        : theme == 'ocean'
            ? const Color(0xffe8f8fc)
            : theme == 'sunset'
                ? const Color(0xffffecdf)
                : const Color(0xfffff8ec);
    return Scaffold(
        backgroundColor: bg,
        extendBody: true,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
            backgroundColor: Colors.transparent,
            forceMaterialTransparency: true,
            toolbarHeight: 76,
            titleSpacing: 12,
            title: Row(spacing: 8, children: [
              Expanded(
                  child: statPill(
                      'Streak', "${p['streak']}", const Color(0xffff6638))),
              Expanded(
                  child: statPill('XP', "${p['xp']}", const Color(0xffffd449))),
              Expanded(
                  child: statPill(
                      'Gems', "${p['gems']}", const Color(0xff36c9fa))),
            ]),
            actions: [
              IconButton(
                  onPressed: reload,
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh))
            ]),
        body: content(c, bg),
        bottomNavigationBar: Padding(
            padding: EdgeInsets.only(
                bottom: kIsWeb && CloudService.emulator ? 44 : 0),
            child: GlassNavigation(
              connected: true,
              selectedIndex: tab,
              onSelected: (i) {
                setState(() => tab = i);
                if (i == 1 && classes.isNotEmpty && selectedClass == null)
                  action(() => selectLobby(classes.first['id']));
                if (i == 4) action(loadPractice);
                if (i == 2) {
                  action(() async {
                    final ranking =
                        await cloud.call('/league') as Map<String, dynamic>;
                    if (mounted) setState(() => league = ranking);
                  });
                }
              },
            )));
  }

  Widget content(BuildContext c, Color bg) => loading
      ? const Center(child: CircularProgressIndicator())
      : error != null
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(error!),
              FilledButton(onPressed: reload, child: const Text('Try again'))
            ]))
          : CurrentLessonJump(
              child: CurrentLessonJump(
                  child: UnderBarContent(
                      color: bg,
                      child: Builder(
                          builder: (body) => RefreshIndicator(
                              edgeOffset: MediaQuery.paddingOf(body).top,
                              onRefresh: reload,
                              child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  key: PageStorageKey('connected-$tab'),
                                  padding: UnderBarContent.listPadding(body,
                                      horizontal:
                                          ((MediaQuery.sizeOf(c).width - 720) /
                                                  2)
                                              .clamp(20.0, double.infinity),
                                      top: 20),
                                  children: [
                                    if (p['activeSession'] != null)
                                      Card(
                                          child: ListTile(
                                              title: const Text(
                                                  'Continue your unfinished lesson'),
                                              leading:
                                                  const Icon(Icons.play_circle),
                                              onTap: resumeLesson,
                                              trailing: IconButton(
                                                  tooltip:
                                                      'Discard unfinished lesson',
                                                  icon: const Icon(Icons
                                                      .delete_outline_rounded),
                                                  onPressed:
                                                      () => action(() async {
                                                            final confirm = await showDialog<
                                                                    bool>(
                                                                context: c,
                                                                builder: (d) =>
                                                                    AlertDialog(
                                                                        title: const Text(
                                                                            'Discard this lesson?'),
                                                                        content:
                                                                            const Text('You will lose your answers for this session.'),
                                                                        actions: [
                                                                          TextButton(
                                                                              onPressed: () => Navigator.pop(d),
                                                                              child: const Text('Cancel')),
                                                                          FilledButton(
                                                                              onPressed: () => Navigator.pop(d, true),
                                                                              child: const Text('Discard session'))
                                                                        ]));
                                                            if (confirm !=
                                                                    true ||
                                                                !mounted)
                                                              return;
                                                            await cloud.call(
                                                                '/sessions/${p['activeSession']}',
                                                                method:
                                                                    'DELETE');
                                                            await cloud
                                                                .refresh();
                                                          })))),
                                    if (!widget.weeklyOnly)
                                      Text(
                                          [
                                            'Classic Campaign',
                                            'Classroom',
                                            'This week’s league',
                                            'Rewards and achievements',
                                            'Your profile'
                                          ][tab],
                                          style: Theme.of(c)
                                              .textTheme
                                              .headlineMedium),
                                    const SizedBox(height: 16),
                                    ...switch (tab) {
                                      0 => campaignWidgets(classic!, 'classic'),
                                      1 => weeklyWidgets(),
                                      2 => leagueWidgets(),
                                      3 => rewardWidgets(),
                                      _ => profileWidgets()
                                    }
                                  ]))))));

  Future<void> resumeLesson() => action(() async {
        final session = await cloud.call('/sessions/${p['activeSession']}')
            as Map<String, dynamic>;
        if (session['finished'] == true) {
          await cloud.refresh();
          return;
        }
        if (!mounted) return;
        await Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => OnlineLesson(cloud: cloud, session: session)));
        await reload();
      });
  List<Widget> campaignWidgets(Map<String, dynamic> campaign, String scope) {
    final mapState = local.AppState();
    final sourceLessons = (campaign['units'] as List)
        .expand((u) => u['lessons'] as List)
        .toList();
    mapState.curriculum =
        local.Curriculum(id: campaign['id'], title: campaign['title'], units: [
      for (final u in campaign['units'])
        local.Unit(
            id: u['id'],
            title: u['title'],
            description: u['description'],
            lessons: [
              for (final l in u['lessons'])
                local.Lesson(
                    id: l['id'],
                    title: l['title'],
                    description: l['description'],
                    intro: l['intro'],
                    example: l['example'],
                    walkthrough: local.CodeStep.read(l),
                    concepts: (l['concepts'] as List).cast<String>(),
                    questions: [])
            ])
    ]);
    for (final l in sourceLessons) {
      if ((p['completed'] as List).contains('$scope:${l['id']}')) {
        mapState.completedLessonIds.add(l['id']);
      }
    }
    final nextLessons = mapState.lessons
        .where((lesson) =>
            mapState.isUnlocked(lesson) &&
            !mapState.completedLessonIds.contains(lesson.id))
        .toList();
    Future<void> openLesson(dynamic item) async {
      final lesson = mapState.lessons.firstWhere((l) => l.id == item['id']);
      final unit = mapState.curriculum!.units
          .firstWhere((u) => u.lessons.contains(lesson));
      final start = await Navigator.of(context).push<bool>(MaterialPageRoute(
          builder: (intro) => LessonIntroScreen(
              lesson: lesson,
              levelNumber: mapState.lessons.indexOf(lesson) + 1,
              unitTitle: unit.title,
              alreadyComplete: mapState.completedLessonIds.contains(lesson.id),
              questionCount: (item['questions'] as List).length,
              startLabel: 'Start lesson',
              onStart: () => Navigator.pop(intro, true))));
      if (start == true && mounted) await _startOnlineLesson(item);
    }

    final todayKey = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final today = (p['days'] as Map)[todayKey] as num? ?? 0;
    final dailyGoal = (p['dailyGoal'] as num?) ?? 10;
    return [
      if (scope != 'classic')
        WeeklyBanner(
            lobby: classes.firstWhere((v) => v['id'] == selectedClass)['title'],
            title: campaign['title'],
            done: mapState.completedLessonIds.length,
            total: sourceLessons.length,
            board: () => action(() async {
                  final board = await cloud.call(
                      '/classes/$selectedClass/campaigns/$selectedCampaign/standings');
                  if (mounted)
                    await showStandings(context, campaign['title'],
                        board['members'], board['total']);
                }))
      else
        Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: const Color(0xff242442),
                borderRadius: BorderRadius.circular(22)),
            child: Row(children: [
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(campaign['title'],
                        style: const TextStyle(
                            color: Colors.white,
                            fontFamily: 'Lilita',
                            fontSize: 24)),
                    const SizedBox(height: 14),
                    Text(
                        '${mapState.completedLessonIds.length} of ${sourceLessons.length} ${sourceLessons.length == 1 ? 'level' : 'levels'} complete',
                        style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                        value: mapState.progress,
                        color: const Color(0xffffd449)),
                  ])),
              const SizedBox(width: 12),
              SvgPicture.asset('assets/art/map_wave.svg',
                  width: 80, height: 80),
            ])),
      const SizedBox(height: 20),
      if (nextLessons.isNotEmpty && p['activeSession'] == null)
        FilledButton.icon(
            onPressed: () => openLesson(sourceLessons
                .firstWhere((l) => l['id'] == nextLessons.first.id)),
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Continue learning')),
      if (scope == 'classic') ...[
        const SizedBox(height: 20),
        Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .75),
                borderRadius: BorderRadius.circular(18)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                SvgPicture.asset('assets/art/XP.svg', width: 34, height: 34),
                const SizedBox(width: 8),
                const Expanded(
                    child: Text('Daily practice goal',
                        style: TextStyle(fontWeight: FontWeight.w800))),
                Text('${today.toInt()} / ${dailyGoal.toInt()}')
              ]),
              const SizedBox(height: 14),
              ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                      value: (today / dailyGoal).clamp(0.0, 1.0),
                      minHeight: 7,
                      color: const Color(0xff32c7ac),
                      backgroundColor: const Color(0xffe7deff))),
            ])),
      ],
      const SizedBox(height: 16),
      OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: () async {
            final chosen =
                await showSyllabus(context, mapState, questionCounts: {
              for (final item in sourceLessons)
                item['id'] as String: (item['questions'] as List).length
            });
            if (mounted && chosen != null) {
              await openLesson(
                  sourceLessons.firstWhere((l) => l['id'] == chosen.id));
            }
          },
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(mapState.curriculum!.units.length == 1
              ? 'Browse lessons'
              : 'Browse all ${mapState.curriculum!.units.length} units')),
      const SizedBox(height: 24),
      CampaignIslands(
          weekly: scope != "classic",
          state: mapState,
          onLesson: (l) =>
              openLesson(sourceLessons.firstWhere((j) => j['id'] == l.id)))
    ];
  }

  Future<void> _startOnlineLesson(dynamic lesson) async {
    await action(() async {
      final data = {
        'lessonId': lesson['id'],
        if (tab == 1) 'classId': selectedClass,
        if (tab == 1) 'campaignId': selectedCampaign
      };
      final session = await cloud.call('/sessions', method: 'POST', data: data);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => OnlineLesson(
              cloud: cloud, session: session as Map<String, dynamic>)));
      await reload();
    });
  }

  bool joining = false;
  int selection = 0;
  Future<void> selectLobby(String id, {String? campaign}) async {
    final request = ++selection;
    final items =
        await cloud.call('/classes/$id/campaigns$learnerView') as List;
    if (!mounted || request != selection) return;
    final desired = campaign ?? (id == selectedClass ? selectedCampaign : null);
    final chosen = items.isEmpty
        ? null
        : items.any((w) => w['id'] == desired)
            ? desired
            : items.last['id'] as String;
    final content = chosen == null
        ? null
        : await cloud.call('/classes/$id/campaigns/$chosen$learnerView');
    if (!mounted || request != selection) return;
    setState(() {
      joining = false;
      selectedClass = id;
      weeks = items;
      weekly = content;
      selectedCampaign = chosen;
    });
  }

  List<Widget> weeklyWidgets() {
    if (classes.isEmpty || joining)
      return [
        LobbyForm(
            name: p['name'],
            join: (code, _) async {
              final joined = await cloud
                  .call('/classes/join', method: 'POST', data: {'code': code});
              final updated = await cloud.call('/classes$learnerView') as List;
              if (!mounted) return;
              setState(() {
                classes = updated;
                joining = true;
              });
              await selectLobby(joined['id'],
                  campaign: joined['campaignId'] as String?);
            }),
        if (classes.isNotEmpty)
          TextButton(
              onPressed: () => setState(() => joining = false),
              child: const Text('Back to my classes'))
      ];
    return [
      Row(children: [
        Expanded(
            child: DropdownButton<String>(
                isExpanded: true,
                value: classes.any((v) => v['id'] == selectedClass)
                    ? selectedClass
                    : null,
                hint: const Text('Choose a class'),
                items: [
                  for (final cls in classes)
                    DropdownMenuItem<String>(
                        value: cls['id'],
                        child:
                            Text(cls['title'], overflow: TextOverflow.ellipsis))
                ],
                onChanged: (id) => action(() => selectLobby(id!)))),
        IconButton(
            tooltip: 'Join another class',
            icon: const Icon(Icons.group_add_rounded),
            onPressed: () {
              selection++;
              setState(() => joining = true);
            })
      ]),
      if (weeks.length > 1)
        DropdownButton<String>(
            isExpanded: true,
            value: selectedCampaign,
            items: [
              for (final w in weeks)
                DropdownMenuItem<String>(
                    value: w['id'],
                    child: Text(
                        w['week'] == null
                            ? w['title']
                            : 'Week ${w['week']} · ${w['title']}',
                        overflow: TextOverflow.ellipsis))
            ],
            onChanged: (id) =>
                action(() => selectLobby(selectedClass!, campaign: id))),
      const SizedBox(height: 16),
      if (selectedClass != null && weeks.isEmpty)
        const Text(
            'Your instructor hasn’t published an assignment yet. Pull down to refresh.'),
      if (weekly != null)
        ...campaignWidgets(weekly!['content'] as Map<String, dynamic>,
            '$selectedClass:$selectedCampaign:v${weekly!['version']}')
    ];
  }

  List<Widget> leagueWidgets() => [
        Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: SwitchListTile(
              title: const Text('Join the weekly league',
                  style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text(
                  'Share your display name and weekly XP. You can leave at any time.'),
              value: p['leagueOptIn'] == true,
              onChanged: (enabled) => action(() async {
                await cloud.update({'leagueOptIn': enabled});
                final updated =
                    await cloud.call('/league') as Map<String, dynamic>;
                if (mounted) setState(() => league = updated);
              }),
            )),
        const Text(
            'New lessons earn league XP. You keep your progress when you leave.'),
        const SizedBox(height: 10),
        Text('Week beginning ${league!['week']} · UTC'),
        const SizedBox(height: 16),
        if ((league!['members'] as List).isEmpty)
          const Text('No scores shared yet this week.'),
        for (final m in league!['members'])
          Card(
              child: ListTile(
                  leading: CircleAvatar(child: Text('${m['rank']}')),
                  title: Text(m['name']),
                  trailing: Text('${m['xp']} XP'),
                  selected: m['self'] == true)),
      ];
  List<Widget> rewardWidgets() {
    final inventory = p['inventory'] as List;
    final completed = (p['completed'] as List).length;
    return [
      Text(
          'Today: ${(p['days'] as Map)[DateTime.now().toUtc().toIso8601String().substring(0, 10)] ?? 0} / ${p['dailyGoal']} questions',
          style: const TextStyle(fontFamily: 'Lilita', fontSize: 22)),
      const SizedBox(height: 20),
      for (final n in [1, 3, 10, 30, 33, 51])
        Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
                leading: Icon(
                    completed >= n
                        ? Icons.emoji_events_rounded
                        : Icons.lock_outline,
                    size: 32,
                    color: completed >= n ? sea : const Color(0xff6745b5)),
                title: Text(n == 1 ? 'First lesson' : '$n lessons completed'),
                subtitle: Text(completed >= n
                    ? 'Achievement unlocked'
                    : 'Keep practicing'))),
      const Divider(),
      const Text('Reward shop',
          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
      for (final item in [
        ('cap', 'Explorer cap', 80),
        ('robot', 'Robot avatar', 120),
        ('ocean', 'Ocean theme', 60),
        ('sunset', 'Sunset theme', 60),
        ('freeze', 'Streak freeze', 100)
      ])
        Card(
            child: ListTile(
                title: Text(item.$2),
                subtitle: Text('${item.$3} gems'),
                trailing: FilledButton(
                    onPressed:
                        inventory.contains(item.$1) && item.$1 != 'freeze'
                            ? null
                            : () => action(() => cloud.buy(item.$1)),
                    child: Text(
                        inventory.contains(item.$1) && item.$1 != 'freeze'
                            ? 'Owned'
                            : 'Unlock'))))
    ];
  }

  List<Widget> profileWidgets() => [
        if (p['avatar'] == 'hex')
          SvgPicture.asset('assets/art/map_wave.svg', height: 104)
        else
          CircleAvatar(
              radius: 44,
              child: Text(
                  p['avatar'] == 'robot'
                      ? '🤖'
                      : p['avatar'] == 'cap'
                          ? '🧢'
                          : '🦊',
                  style: const TextStyle(fontSize: 43))),
        Text(p['name'],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        Text(cloud.accountEmail, textAlign: TextAlign.center),
        const SizedBox(height: 18),
        FilledButton.icon(
            onPressed: reviewPlan?['available'] == 0
                ? null
                : () => action(() async {
                      final session =
                          await cloud.call('/review', method: 'POST');
                      if (!mounted) return;
                      await Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => OnlineLesson(
                              review: true,
                              cloud: cloud,
                              session: session as Map<String, dynamic>)));
                      await reload();
                    }),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xffeae3ff),
                foregroundColor: const Color(0xff432e83)),
            icon: const Icon(Icons.history_edu_rounded),
            label: Text(reviewPlan?['available'] == 0
                ? 'Practice unlocks after your first answer'
                : (reviewPlan?['count'] ?? 0) > 0
                    ? 'Review mistakes · ${reviewPlan!['count']}'
                    : (reviewPlan?['due'] ?? 0) > 0
                        ? 'Due for review · ${reviewPlan!['due']}'
                        : 'Mixed practice')),
        const SizedBox(height: 12),
        ListTile(
            title: const Text('Display name'),
            trailing: const Icon(Icons.edit),
            onTap: () => action(() async {
                  final name =
                      await ask('Your display name', initial: p['name']);
                  if (name != null && name.isNotEmpty) {
                    await cloud.update({'name': name});
                  }
                })),
        const SizedBox(height: 14),
        const Text('Daily question goal',
            style: TextStyle(fontFamily: 'Lilita', fontSize: 20)),
        Wrap(spacing: 8, children: [
          for (final n in [5, 10, 15])
            ChoiceChip(
                label: Text('$n'),
                selected: p['dailyGoal'] == n,
                onSelected: (_) => action(() => cloud.update({'dailyGoal': n})))
        ]),
        SwitchListTile(
            title: const Text('Sound effects'),
            value: p['sound'] == true,
            onChanged: (v) => action(() => cloud.update({'sound': v}))),
        const Text('Streaks and daily goals use UTC days.'),
        const Text('Avatar'),
        Wrap(spacing: 8, children: [
          for (final id in ['hex', 'cap', 'robot'])
            if (id == 'hex' || (p['inventory'] as List).contains(id))
              ChoiceChip(
                  label: Text(id),
                  selected: p['avatar'] == id,
                  onSelected: (_) => action(() => cloud.update({'avatar': id})))
        ]),
        const Text('Theme'),
        Wrap(spacing: 8, children: [
          for (final id in ['default', 'ocean', 'sunset'])
            if (id == 'default' || (p['inventory'] as List).contains(id))
              ChoiceChip(
                  label: Text(id),
                  selected: p['theme'] == id,
                  onSelected: (_) => action(() => cloud.update({'theme': id})))
        ]),
        TextButton(
            onPressed: () => action(() => cloud.resetPassword()),
            child: const Text('Send password reset email')),
        VerifyEmail(cloud),
        OutlinedButton(
            onPressed: () => action(cloud.signOut),
            child: const Text('Sign out')),
        ListTile(
            title: const Text('Course sources'),
            subtitle: const Text(
                'Original PlayToCode lessons with adapted Exercism C++ concepts. MIT license.')),
        TextButton(
            onPressed: () => showLicensePage(
                context: context, applicationName: 'PlayToCode'),
            child: const Text('Open source licenses')),
        const SizedBox(height: 24),
        TextButton(
            onPressed: () => action(() async {
                  final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                              title: const Text('Delete your account?'),
                              content: const Text(
                                  'This permanently removes your account and learning progress.'),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: const Text('Cancel')),
                                TextButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    child: const Text('Delete account'))
                              ]));
                  if (confirmed == true) {
                    await cloud.call('/account', method: 'DELETE');
                    await cloud.signOut();
                  }
                }),
            child: const Text('Delete account',
                style: TextStyle(color: Colors.red)))
      ];
}

class OnlineLesson extends StatefulWidget {
  final CloudService cloud;
  final Map<String, dynamic> session;
  final bool review;
  const OnlineLesson(
      {super.key,
      this.review = false,
      required this.cloud,
      required this.session});
  @override
  State<OnlineLesson> createState() => _OnlineLessonState();
}

class _OnlineLessonState extends State<OnlineLesson> {
  late Map<String, dynamic> q;
  Map<String, dynamic>? result;
  int index = 0;
  int? selection;
  List<int> order = [];
  final typed = TextEditingController();
  bool get blocks => q['type'] == 'blocks';
  bool get writing => q['type'] == 'typed';
  bool get ordered => q['type'] == 'order' || blocks;
  dynamic get submission => writing
      ? typed.text
      : ordered
          ? List<int>.of(order)
          : selection;
  bool get ready => writing
      ? typed.text.trim().isNotEmpty
      : ordered
          ? !order.contains(-1)
          : selection != null;
  final questionScroll = ScrollController();
  @override
  void dispose() {
    typed.dispose();
    questionScroll.dispose();
    super.dispose();
  }

  bool busy = false;
  String? error;
  @override
  void initState() {
    super.initState();
    q = widget.session['question'] as Map<String, dynamic>;
    index = widget.session['index'] as int? ?? 0;
    resetOrder();
    final draft = widget.session['draft'];
    if (writing && draft is String) {
      typed.text = draft;
    } else if (ordered && draft is List) {
      order = List<int>.from(draft);
    } else if (draft is int) {
      selection = draft;
    }
  }

  void resetOrder() {
    typed.clear();
    order = blocks
        ? List.filled('___'.allMatches(q['code'] as String).length, -1)
        : List.generate((q['options'] as List).length, (i) => i);
    selection = null;
    if (questionScroll.hasClients) questionScroll.jumpTo(0);
  }

  Future<void> _answerFeedback(Cue fallback) async {
    final cloud = widget.cloud;
    final finished = result?['finished'] == true;
    final review = widget.review ||
        widget.session['review'] == true ||
        widget.session['type'] == 'review' ||
        result?['review'] == true;
    if (finished && !review && cloud.profile?['streak'] is int) {
      final now = DateTime.now().toUtc();
      final account = cloud.accountId;
      if (account != null && await claimCelebration('account.$account', now)) {
        if (!mounted) return;
        final previous = cloud.profile?['streak'] as int;
        final today = now.toIso8601String().substring(0, 10);
        final practiced = (cloud.profile?['days']?[today] ?? 0) > 0;
        var count = practiced && previous > 0 ? previous : previous + 1;
        try {
          await cloud.refresh().timeout(const Duration(milliseconds: 600));
          final confirmed = cloud.profile?['streak'];
          if (confirmed is int && confirmed > 0) count = confirmed;
        } catch (_) {/* Use the last known practice day when offline. */}
        if (!mounted) return;
        celebrateStreak(context, count - 1, count,
            sound: cloud.profile?['sound'] == true);
        return;
      }
    }
    if (mounted)
      LessonEffects.play(fallback, sound: cloud.profile?['sound'] == true);
  }

  Future<void> check() async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final r = await widget.cloud.call(
          '/sessions/${widget.session['id']}/answer',
          method: 'POST',
          data: {'index': index, 'answer': submission});
      if (mounted) {
        setState(() => result = r as Map<String, dynamic>);
        final finished = result!['finished'] == true;
        final perfect =
            result!['score'] != null && result!['score'] == result!['total'];
        unawaited(_answerFeedback(finished
            ? (perfect ? Cue.perfect : Cue.complete)
            : (result!['correct'] == true ? Cue.correct : Cue.retry)));
        combo = result!['correct'] == true ? combo + 1 : 0;
      }
    } catch (e) {
      if (mounted) setState(() => error = CloudService.explain(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  int combo = 0;
  Widget lessonAction(BuildContext context) {
    final r = result;
    if (r == null) return _actionButton(context);
    final correct = r['correct'] == true;
    final key = r['correctAnswer'];
    return AnswerFeedback(
        correct: correct,
        combo: combo,
        explanation: r['explanation'],
        solution: correct
            ? null
            : writing
                ? key as String
                : ordered
                    ? (key as List).map((i) => q['options'][i]).join(' → ')
                    : q['options'][key],
        reward: r['finished'] == true
            ? "${r['score']} / ${r['total']} correct · +${r['xpEarned']} XP · +${r['gemsEarned']} gems"
            : null,
        button: _actionButton(context));
  }

  Widget _actionButton(BuildContext context) {
    if (result == null) {
      return FilledButton(
          onPressed: busy || !ready ? null : check,
          child: Text(
              busy ? (leaving ? 'Saving…' : 'Checking…') : 'Check answer'));
    }
    if (result!['finished'] == true) {
      return FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back to campaign'));
    }
    return FilledButton(
        onPressed: () => setState(() {
              q = result!['question'] as Map<String, dynamic>;
              index = result!['index'];
              result = null;
              resetOrder();
            }),
        child: const Text('Continue'));
  }

  bool leaving = false;
  bool allowPop = false;
  Future<void> leave() async {
    if (busy || leaving) return;
    if (result?['finished'] == true) {
      Navigator.pop(context);
      return;
    }
    leaving = true;
    final choice = await showBreakSheet(context, index, widget.session['total'],
        checked: result != null, connected: true);
    if (!mounted) return;
    if (choice == null) {
      leaving = false;
      return;
    }
    setState(() => busy = true);
    try {
      final path = '/sessions/${widget.session['id']}';
      if (choice == 'discard') {
        await widget.cloud.call(path, method: 'DELETE');
      } else if (result == null && (ready || blocks)) {
        await widget.cloud.call('$path/draft',
            method: 'PUT', data: {'index': index, 'answer': submission});
      }
      if (!mounted) return;
      setState(() => allowPop = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.pop(context);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        leaving = false;
        busy = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(CloudService.explain(e))));
    }
  }

  @override
  Widget build(BuildContext c) => PopScope(
      canPop: allowPop || result?['finished'] == true,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) leave();
      },
      child: Scaffold(
          appBar: AppBar(
              leading: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  tooltip: 'Leave lesson',
                  onPressed: busy ? null : leave),
              title: Semantics(
                  label: 'Question ${index + 1} of ${widget.session['total']}',
                  child: LessonProgress((index + (result == null ? 0 : 1)) /
                      (widget.session['total'] as int))),
              actions: [
                Padding(
                    padding: const EdgeInsets.only(right: 20),
                    child: Text('${index + 1}/${widget.session['total']}',
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w800)))
              ]),
          bottomNavigationBar: SafeArea(
              top: false,
              minimum: EdgeInsets.fromLTRB(
                  20, 12, 20, kIsWeb && CloudService.emulator ? 44 : 12),
              child: Center(
                  heightFactor: 1,
                  child: SizedBox(width: 640, child: lessonAction(c)))),
          body: SafeArea(
              child: Center(
                  child: SizedBox(
                      width: 688,
                      child: ListView(
                          controller: questionScroll,
                          padding: const EdgeInsets.all(24),
                          children: [
                            QuestionHeading(
                                prompt: q['prompt'],
                                type: q['type'],
                                level: widget.review ||
                                        widget.session['review'] == true
                                    ? 'Review'
                                    : null),
                            const SizedBox(height: 16),
                            if (!blocks &&
                                q['code'] != null &&
                                q['code'].isNotEmpty)
                              Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: CodeExample(q['code'],
                                      blank: q['type'] == 'blank',
                                      inserted: selection == null
                                          ? null
                                          : q['options'][selection])),
                            if (writing)
                              TextField(
                                  controller: typed,
                                  enabled: !busy && result == null,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  maxLength: 3000,
                                  decoration: const InputDecoration(
                                      labelText: 'Type the missing code',
                                      counterText: ''),
                                  onChanged: (_) => setState(() {}))
                            else if (blocks)
                              BlockProgram(
                                  key: ValueKey(q['id']),
                                  question: local.Question(
                                      id: q['id'],
                                      type: 'blocks',
                                      prompt: q['prompt'],
                                      code: q['code'],
                                      options: List<String>.from(q['options']),
                                      hint: q['hint'],
                                      explanation: ''),
                                  slots: order,
                                  locked: busy || result != null,
                                  change: (next) =>
                                      setState(() => order = next))
                            else if (q['type'] == 'order')
                              OrderEditor(
                                  key: ValueKey(q['id']),
                                  lines: List<String>.from(q['options']),
                                  order: order,
                                  locked: busy || result != null,
                                  change: (next) =>
                                      setState(() => order = next))
                            else
                              ...List.generate(
                                  (q['options'] as List).length,
                                  (i) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 8),
                                      child: OutlinedButton.styleFrom(
                                              minimumSize: const Size(0, 52),
                                              disabledForegroundColor:
                                                  const Color(0xff242442),
                                              textStyle: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600),
                                              backgroundColor: result != null &&
                                                      result!['correctAnswer'] ==
                                                          i
                                                  ? const Color(0xffe1f6ed)
                                                  : selection == i
                                                      ? result != null
                                                          ? const Color(
                                                              0xffffe2e5)
                                                          : const Color(
                                                              0xffe7deff)
                                                      : null,
                                              side: BorderSide(
                                                  color: selection == i
                                                      ? const Color(0xff7958ed)
                                                      : const Color(0xffb8b2c9),
                                                  width:
                                                      selection == i ? 2 : 1))
                                          .letButton(() {
                                        if (result != null || busy) return;
                                        LessonEffects.play(Cue.tap,
                                            sound: widget
                                                    .cloud.profile?['sound'] ==
                                                true);
                                        setState(() => selection = i);
                                      }, q['options'][i],
                                              enabled:
                                                  !busy && result == null))),
                            const SizedBox(height: 12),
                            TextButton(
                                onPressed: () => showDialog<void>(
                                    context: c,
                                    builder: (c) => AlertDialog(
                                            title: const Text('A little hint'),
                                            content: Text(q['hint']),
                                            actions: [
                                              TextButton(
                                                  onPressed: () =>
                                                      Navigator.pop(c),
                                                  child: const Text('Got it'))
                                            ])),
                                child: const Text('Show hint')),
                            if (error != null)
                              Text(error!,
                                  style: const TextStyle(color: Colors.red)),
                          ]))))));
}

extension on ButtonStyle {
  Widget letButton(VoidCallback onTap, String label, {required bool enabled}) =>
      OutlinedButton(
          style: this,
          onPressed: enabled ? onTap : null,
          child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(label)));
}

class _TextPromptDialog extends StatefulWidget {
  final String title, initial;
  const _TextPromptDialog({required this.title, required this.initial});
  @override
  State<_TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<_TextPromptDialog> {
  late final controller = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
          title: Text(widget.title),
          content: TextField(
              controller: controller,
              autofocus: true,
              maxLength: 100,
              onSubmitted: (_) =>
                  Navigator.pop(context, controller.text.trim())),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            FilledButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: const Text('Save')),
          ]);
}
