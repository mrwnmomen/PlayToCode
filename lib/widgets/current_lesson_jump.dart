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
    final render = target?.mounted == true ? target!.findRenderObject() : null;
    var show = false;
    if (render is RenderBox && render.attached) {
      final y = render.localToGlobal(Offset.zero).dy;
      final edge = MediaQuery.paddingOf(context).top + 76;
      show = y + render.size.height * .65 < edge;
    }
    if (show != visible) setState(() => visible = show);
  }

  void refresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) => check());
  }

  @override
  Widget build(BuildContext context) => NotificationListener<
          ScrollNotification>(
      onNotification: (n) {
        refresh();
        return false;
      },
      child: Stack(children: [
        Positioned.fill(child: widget.child),
        Positioned(
            right: 18,
            bottom: MediaQuery.paddingOf(context).bottom.clamp(0, 48) + 92,
            child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 190),
                switchInCurve: Curves.easeOutBack,
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: !visible
                    ? const SizedBox.shrink()
                    : Tooltip(
                        message: 'Back to current lesson',
                        child: DecoratedBox(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(21),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Color(0xff242442),
                                      offset: Offset(0, 4)),
                                  BoxShadow(
                                      color: Color(0x247958ed),
                                      blurRadius: 14,
                                      offset: Offset(0, 6))
                                ]),
                            child: Material(
                                color: const Color(0xfff3edff),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(21),
                                    side: const BorderSide(
                                        color: Color(0xff242442), width: 2)),
                                clipBehavior: Clip.antiAlias,
                                child: InkWell(
                                    onTap: () {
                                      final anchor = target;
                                      if (anchor != null && anchor.mounted)
                                        Scrollable.ensureVisible(anchor,
                                            alignment: .38,
                                            duration:
                                                MediaQuery.disableAnimationsOf(
                                                        context)
                                                    ? Duration.zero
                                                    : const Duration(
                                                        milliseconds: 460),
                                            curve: Curves.easeInOutCubic);
                                    },
                                    child: const SizedBox.square(
                                        dimension: 54,
                                        child: Stack(
                                            alignment: Alignment.center,
                                            children: [
                                              Icon(Icons.arrow_upward_rounded,
                                                  color: Color(0xff633ac4),
                                                  size: 34),
                                              Positioned(
                                                  top: 6,
                                                  right: 5,
                                                  child: Icon(
                                                      Icons
                                                          .auto_awesome_rounded,
                                                      size: 13,
                                                      color:
                                                          Color(0xff9f6a00))),
                                            ])))))))),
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
