import 'dart:async';
import 'package:flutter/material.dart';
import '../services/cloud_service.dart';

class VerifyEmail extends StatefulWidget {
  const VerifyEmail(this.cloud, {super.key});
  final CloudService cloud;
  @override
  State<VerifyEmail> createState() => _VerifyState();
}

class _VerifyState extends State<VerifyEmail> with WidgetsBindingObserver {
  Timer? timer;
  String? notice;
  bool busy = false;
  CloudService get cloud => widget.cloud;
  int get remaining => cloud.verificationWait;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    notice = cloud.verificationNotice;
    tick();
  }

  void tick() {
    timer?.cancel();
    if (remaining > 0 && !cloud.emailVerified) {
      timer = Timer(const Duration(seconds: 1), () {
        if (mounted) {
          setState(() {});
          tick();
        }
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !cloud.emailVerified)
      check(false);
  }

  Future<void> check(bool send) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      if (send) {
        await cloud.requestEmailVerification();
        notice = cloud.verificationNotice;
      } else {
        await cloud.refreshVerification();
        notice =
            'Still waiting for confirmation. Open the link sent to ${cloud.accountEmail} and check your spam folder.';
      }
    } catch (e) {
      notice = CloudService.explain(e);
    } finally {
      if (mounted) {
        setState(() => busy = false);
        tick();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (cloud.emailVerified)
      return const ListTile(
          leading: Icon(Icons.verified_rounded, color: Color(0xff148065)),
          title: Text('Email verified'));
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (notice != null) Semantics(liveRegion: true, child: Text(notice!)),
          const SizedBox(height: 6),
          FilledButton.icon(
              onPressed: busy || remaining > 0 ? null : () => check(true),
              icon: const Icon(Icons.mark_email_unread_outlined),
              label: Text(busy
                  ? 'Checking…'
                  : remaining > 0
                      ? 'Resend in ${remaining}s'
                      : 'Verify email')),
          TextButton(
              onPressed: busy ? null : () => check(false),
              child: const Text('I opened the link · Check status')),
        ]));
  }
}
