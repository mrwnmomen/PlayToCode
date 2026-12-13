import 'package:flutter/material.dart';

class CurrentLessonJump extends StatefulWidget {
  const CurrentLessonJump({super.key, required this.child});
  final Widget child;
  @override
  State<CurrentLessonJump> createState() => _JumpState();
}

class _JumpState extends State<CurrentLessonJump> {
  BuildContext? target;
  bool visible = false;
  void check() {
    if (!mounted) return;
    final render = target?.findRenderObject();
    var show = false;
    if (render is RenderBox && render.attached) {
      final y = render.localToGlobal(Offset.zero).dy;
      show = y < MediaQuery.paddingOf(context).top + 90;
    }
    if (show != visible) setState(() => visible = show);
  }

  void refresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) => check());
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollNotification>(
          onNotification: (n) {
            refresh();
            return false;
          },
          child: Stack(children: [
            Positioned.fill(child: widget.child),
            if (visible)
              Positioned(
                  right: 20,
                  bottom: MediaQuery.paddingOf(context).bottom + 112,
                  child: FloatingActionButton.small(
                      heroTag: null,
                      backgroundColor: const Color(0xff6541b8),
                      foregroundColor: Colors.white,
                      tooltip: 'Back to current lesson',
                      onPressed: () {
                        final anchor = target;
                        if (anchor != null)
                          Scrollable.ensureVisible(anchor,
                              alignment: .4,
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 450),
                              curve: Curves.easeInOutCubic);
                      },
                      child: const Icon(Icons.arrow_upward_rounded)))
          ]));
}

class CurrentLessonAnchor extends StatefulWidget {
  const CurrentLessonAnchor({super.key, required this.child});
  final Widget child;
  @override
  State<CurrentLessonAnchor> createState() => _AnchorState();
}

class _AnchorState extends State<CurrentLessonAnchor> {
  _JumpState? owner;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    owner = context.findAncestorStateOfType<_JumpState>();
    owner?.target = context;
    owner?.refresh();
  }

  @override
  void dispose() {
    if (owner?.target == context) {
      owner?.target = null;
      owner?.refresh();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
