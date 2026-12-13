import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dev/lab.dart';
import 'dev_main.dart' show Desk;
import 'main.dart' show Foundry, Panel, playToCodeTheme;
import 'screens/online_portal.dart' show AccountScreen;
import 'services/app_state.dart';
import 'services/classic_sync.dart';
import 'services/cloud_service.dart';
import 'services/lesson_effects.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LessonEffects.audioEnabled = true;
  runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PlayToCode Cloud',
      theme: playToCodeTheme(),
      home: const CloudHome()));
}

class CloudHome extends StatefulWidget {
  const CloudHome({super.key});
  @override
  State<CloudHome> createState() => _CloudHomeState();
}

class _CloudHomeState extends State<CloudHome> with WidgetsBindingObserver {
  final cloud = CloudService();
  ClassicSync? sync;
  Lab? lab;
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    cloud.addListener(_account);
    initialize();
  }

  Future<void> initialize() async {
    setState(() {
      loading = true;
      error = null;
    });
    await cloud.initialize();
  }

  void _account() {
    if (!mounted) return;
    if (cloud.profile == null || cloud.initializationError != null) {
      sync?.dispose();
      sync = null;
      setState(() {
        loading = false;
        error = cloud.initializationError;
      });
    } else if (sync == null) {
      open();
    }
  }

  Future<void> open() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = await rootBundle.loadString('assets/content/classic.json');
      final state = AppState.inMemory(Curriculum.fromJson(jsonDecode(data)));
      final account =
          ClassicSync(cloud, state, await SharedPreferences.getInstance());
      await account.open();
      if (!mounted) {
        account.dispose();
        return;
      }
      LessonEffects.soundOn = () => state.sound;
      setState(() {
        sync = account;
        loading = false;
      });
    } catch (e) {
      if (mounted)
        setState(() {
          error = CloudService.explain(e);
          loading = false;
        });
    }
  }

  Future<void> openLab() async {
    lab ??= Lab(await rootBundle.loadString('assets/content/classic.json'));
    if (!mounted) return;
    final previous = LessonEffects.soundOn;
    LessonEffects.soundOn = () => lab!.state.sound;
    try {
      await Navigator.push(
          context, MaterialPageRoute<void>(builder: (_) => Desk(lab!)));
    } finally {
      LessonEffects.soundOn = previous;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (sync != null) unawaited(sync!.flush());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    sync?.dispose();
    cloud.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (error != null)
      return Scaffold(
          body: Center(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(error!, textAlign: TextAlign.center),
                    FilledButton(
                        onPressed: initialize, child: const Text('Try again')),
                    if (cloud.profile != null)
                      TextButton(
                          onPressed: cloud.signOut,
                          child: const Text('Sign out')),
                    OutlinedButton(
                        onPressed: openLab, child: const Text('Open Lab')),
                  ]))));
    final account = sync;
    if (account == null) return AccountScreen(cloud: cloud, openLab: openLab);
    return ListenableBuilder(
        listenable: account.state,
        builder: (_, __) => Foundry(
            state: account.state, cloudPanel: CloudPanel(account, openLab)));
  }
}

class CloudPanel extends StatefulWidget {
  final ClassicSync sync;
  final VoidCallback openLab;
  const CloudPanel(this.sync, this.openLab, {super.key});
  @override
  State<CloudPanel> createState() => _CloudPanelState();
}

class _CloudPanelState extends State<CloudPanel> {
  bool busy = false;
  Future<void> run(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(CloudService.explain(e))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> resolve() async {
    final sync = widget.sync;
    final pick = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
                title: const Text('Choose a save'),
                content: const Text(
                    'Progress changed on another device. The save you choose will replace the other copy.'),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: const Text('Cancel')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Use cloud save')),
                  TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Keep this device')),
                ]));
    if (pick != null && mounted) await sync.resolve(useCloud: pick);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sync;
    final cloud = s.cloud;
    return ListenableBuilder(
        listenable: s,
        builder: (_, __) => Panel(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(children: [
              ListTile(
                  leading: Icon(
                      s.dirty
                          ? Icons.cloud_upload_outlined
                          : Icons.cloud_done_rounded,
                      color: const Color(0xff7958ed),
                      size: 30),
                  title: Text(cloud.accountEmail),
                  subtitle: Text(s.conflict
                      ? 'Choose which progress to keep'
                      : s.error ??
                          (s.dirty
                              ? 'Saving Classic progress…'
                              : 'Classic progress synced')),
                  trailing: busy
                      ? const SizedBox.square(
                          dimension: 20, child: CircularProgressIndicator())
                      : IconButton(
                          tooltip: s.conflict ? 'Choose save' : 'Sync now',
                          onPressed: () => run(s.conflict ? resolve : s.flush),
                          icon: const Icon(Icons.sync_rounded))),
              if (!cloud.emailVerified)
                ListTile(
                    leading: const Icon(Icons.mark_email_read_outlined),
                    title: const Text('Verify email'),
                    onTap: busy
                        ? null
                        : () => run(() async {
                              await cloud.requestEmailVerification();
                              if (mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Check your inbox for a verification link.')));
                            })),
              ListTile(
                  leading: const Icon(Icons.science_rounded),
                  title: const Text('Open Lab'),
                  subtitle:
                      const Text('Experiment without changing your progress'),
                  onTap: busy ? null : widget.openLab),
              ListTile(
                  leading: const Icon(Icons.logout_rounded),
                  title: const Text('Sign out'),
                  onTap: busy
                      ? null
                      : () => run(() async {
                            await s.flush();
                            if (s.dirty)
                              throw Exception(
                                  'Sync or resolve your save before signing out.');
                            await cloud.signOut();
                          })),
            ])));
  }
}
