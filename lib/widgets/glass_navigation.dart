import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const menuAccent = Color(0xff6745b5);
const menuMuted = Color(0xff696574);
const menuHighlight = Color(0xfff1edfc);

/// Translucent bar with optional native navigation on iOS.
class GlassNavigation extends StatefulWidget {
  const GlassNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.connected = false,
  }) : assert(selectedIndex >= 0 && selectedIndex < (connected ? 5 : 4));

  final int selectedIndex;
  final bool connected;
  final ValueChanged<int> onSelected;

  @override
  State<GlassNavigation> createState() => _GlassNavigationState();
}

class _GlassNavigationState extends State<GlassNavigation> {
  MethodChannel? _channel;
  List<String> get _labels => widget.connected
      ? const ['Classic', 'Weekly', 'League', 'Rewards', 'Profile']
      : const ['Classic', 'Weekly', 'Quests', 'Profile'];
  List<IconData> get _icons => [
        Icons.map_rounded,
        Icons.calendar_month_rounded,
        Icons.emoji_events_rounded,
        if (widget.connected) Icons.redeem_rounded,
        Icons.account_circle_rounded,
      ];

  @override
  void didUpdateWidget(covariant GlassNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _channel?.invokeMethod<void>('select', widget.selectedIndex);
    }
  }

  void _onPlatformViewCreated(int id) {
    final channel = MethodChannel('playtocode/glass_navigation/$id');
    _channel = channel;
    channel.setMethodCallHandler((call) async {
      if (call.method == 'selected' && mounted) {
        final index = call.arguments;
        if (index is int && index >= 0 && index < 4) {
          widget.onSelected(index);
        }
      }
    });
    channel.invokeMethod<void>('select', widget.selectedIndex);
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: widget.connected
          ? const EdgeInsets.fromLTRB(10, 8, 10, 12)
          : const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: SizedBox(
        height: 76,
        child: !widget.connected &&
                const bool.fromEnvironment('USE_NATIVE_NAV') &&
                !kIsWeb &&
                defaultTargetPlatform == TargetPlatform.iOS
            ? UiKitView(
                viewType: 'playtocode/glass_navigation',
                creationParams: {'selectedIndex': widget.selectedIndex},
                creationParamsCodec: const StandardMessageCodec(),
                onPlatformViewCreated: _onPlatformViewCreated,
              )
            : _buildFlutterNavigation(context),
      ),
    );
  }

  Widget _buildFlutterNavigation(BuildContext context) {
    final reduceTransparency = MediaQuery.of(context).accessibleNavigation;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(38),
        boxShadow: const [
          BoxShadow(
            color: Color(0x142E2544),
            blurRadius: 28,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: reduceTransparency ? 0 : 22,
            sigmaY: reduceTransparency ? 0 : 22,
          ),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: reduceTransparency ? 1 : .84,
              ),
              borderRadius: BorderRadius.circular(38),
              border: Border.all(color: Colors.white.withValues(alpha: .9)),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  AnimatedPositioned(
                    duration: MediaQuery.of(context).disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    left: constraints.maxWidth /
                        _labels.length *
                        widget.selectedIndex,
                    top: 0,
                    bottom: 0,
                    width: constraints.maxWidth / _labels.length,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: menuHighlight,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: const Color(0xFFE5DEF6)),
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(_labels.length, (index) {
                      final selected = index == widget.selectedIndex;
                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: selected,
                          label: _labels[index],
                          child: ExcludeSemantics(
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                enableFeedback: false,
                                splashFactory: InkRipple.splashFactory,
                                borderRadius: BorderRadius.circular(32),
                                onTap: () => widget.onSelected(index),
                                child: SizedBox.expand(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        _icons[index],
                                        size: 28,
                                        color:
                                            selected ? menuAccent : menuMuted,
                                      ),
                                      const SizedBox(height: 4),
                                      Flexible(
                                          child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                _labels[index],
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color: selected
                                                      ? menuAccent
                                                      : menuMuted,
                                                ),
                                              ))),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The scaffold supplies the actual bar heights, including device safe insets.
/// Keep the viewport full-height. Only the first and last items need clearance.
class UnderBarContent extends StatelessWidget {
  const UnderBarContent(
      {super.key,
      required this.color,
      required this.child,
      this.textHeader = false});
  final Color color;
  final bool textHeader;
  final Widget child;

  static EdgeInsets listPadding(BuildContext context,
      {double horizontal = 20, double top = 18}) {
    final bars = MediaQuery.paddingOf(context);
    return EdgeInsets.fromLTRB(
        horizontal, bars.top + top, horizontal, bars.bottom + 24);
  }

  @override
  Widget build(BuildContext context) {
    final bars = MediaQuery.paddingOf(context);
    Widget shade(bool top) {
      final extent = top ? bars.top : bars.bottom;
      // Keep the status area calm while the map stays visible between the pills.
      final transparent = color.withValues(alpha: 0);
      return Positioned(
          top: top ? 0 : null,
          bottom: top ? null : 0,
          left: 0,
          right: 0,
          height: extent + (top ? 6 : 12),
          child: IgnorePointer(
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: top
                              ? Alignment.topCenter
                              : Alignment.bottomCenter,
                          end: top
                              ? Alignment.bottomCenter
                              : Alignment.topCenter,
                          stops: const [
                0,
                .18,
                .38,
                .62,
                .82,
                1
              ],
                          colors: [
                for (final alpha in (top && textHeader
                    ? const [.97, .96, .93, .86, .45]
                    : const [.64, .60, .48, .26, .08]))
                  color.withValues(alpha: alpha),
                transparent
              ])))));
    }

    return Stack(fit: StackFit.expand, children: [
      SafeArea(top: false, bottom: false, child: child),
      if (bars.top > 0) shade(true),
      if (bars.bottom > 0) shade(false)
    ]);
  }
}
