import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

Future<String?> showBreakSheet(BuildContext context, int index, int count,
        {bool checked = false, bool connected = false}) =>
    showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: const Color(0xfffff8ec),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
        builder: (c) => SafeArea(
            child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SvgPicture.asset('assets/art/lesson_think.svg',
                          height: 106),
                      const SizedBox(height: 10),
                      const Text('Take a little break?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontFamily: 'Lilita',
                              fontSize: 28,
                              color: Color(0xff242442))),
                      const SizedBox(height: 8),
                      Text('Question ${index + 1} of $count',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: Color(0xff6745b5))),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                          value: (index + (checked ? 1 : 0)) / count,
                          minHeight: 9,
                          borderRadius: BorderRadius.circular(8),
                          color: const Color(0xff7958ed),
                          backgroundColor: const Color(0xffe7deff)),
                      const SizedBox(height: 14),
                      Text(
                          connected
                              ? (checked
                                  ? 'Resume at the next question within 24 hours of starting this round.'
                                  : 'Keep this answer and resume within 24 hours of starting this round.')
                              : 'Save your place to pick up where you left off.',
                          textAlign: TextAlign.center),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                          style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xff6745b5),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 54)),
                          onPressed: () => Navigator.pop(c),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Keep learning')),
                      const SizedBox(height: 12),
                      OutlinedButton(
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50)),
                          onPressed: () => Navigator.pop(c, 'keep'),
                          child: const Text('Save & leave')),
                      const SizedBox(height: 6),
                      TextButton(
                          onPressed: () => Navigator.pop(c, 'discard'),
                          child: const Text('Discard session',
                              style: TextStyle(color: Color(0xffac3627))))
                    ]))));
