import 'package:flutter/material.dart';

class StreakFlame extends StatelessWidget {
  const StreakFlame(this.days, {required this.size, super.key});
  final int days;
  final double size;
  static const milestones = [1, 7, 30, 50, 100, 365];
  static int tier(int days) => milestones.lastIndexWhere((n) => days >= n);
  @override
  Widget build(BuildContext context) => Semantics(
      label: '$days day streak',
      child: SizedBox.square(
          dimension: size, child: CustomPaint(painter: _Fire(tier(days)))));
}

class _Fire extends CustomPainter {
  const _Fire(this.level);
  final int level;
  static const palette = [
    [0xffabaabe, 0xffdeddeb, 0xfffaf8ff],
    [0xffffad12, 0xffffde37, 0xfffff6af],
    [0xffff541c, 0xffff9622, 0xffffe269],
    [0xffe22336, 0xffff5239, 0xffffb239],
    [0xffd31666, 0xffff4268, 0xffffbb6e],
    [0xffb411b0, 0xffff38b0, 0xffffa4dc],
    [0xff5420cf, 0xffa94dff, 0xff70faff],
  ];
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final colors = palette[level + 1].map(Color.new).toList();
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.4
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xff242442);
    final fire = Path()
      ..moveTo(32, 60)
      ..cubicTo(9, 60, 4, 39, 15, 24);
    if (level >= 1) {
      fire
        ..quadraticBezierTo(14, 30, 21, 32)
        ..cubicTo(18, 21, 32, 17, 26, 4);
    } else {
      fire
        ..quadraticBezierTo(15, 30, 20, 31)
        ..cubicTo(20, 20, 31, 18, 29, 7);
    }
    if (level >= 3) {
      fire
        ..quadraticBezierTo(35, 7, 37, 17)
        ..lineTo(41, 9)
        ..quadraticBezierTo(49, 20, 44, 30);
    } else {
      fire..quadraticBezierTo(44, 15, 42, 31);
    }
    fire
      ..quadraticBezierTo(50, 26, 48, 18)
      ..cubicTo(64, 37, 54, 60, 32, 60)
      ..close();
    canvas.drawPath(
        fire,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors[1], colors[0]])
              .createShader(const Rect.fromLTWH(7, 5, 50, 55)));
    canvas.drawPath(fire, edge);
    final core = Path()
      ..moveTo(32, 56)
      ..cubicTo(21, 56, 17, 46, 23, 38)
      ..lineTo(26, 43)
      ..quadraticBezierTo(34, 36, 31, 24)
      ..quadraticBezierTo(42, 32, 39, 41)
      ..lineTo(44, 36)
      ..cubicTo(49, 46, 43, 56, 32, 56);
    canvas.drawPath(core, Paint()..color = colors[2]);
    if (level >= 2)
      canvas.drawPath(
          Path()
            ..moveTo(32, 53)
            ..quadraticBezierTo(24, 51, 34, 39)
            ..quadraticBezierTo(41, 50, 32, 53),
          Paint()..color = Colors.white);
    void spark(double x, double y, double r) {
      final path = Path()
        ..moveTo(x, y - r)
        ..lineTo(x + r * .55, y)
        ..lineTo(x, y + r)
        ..lineTo(x - r * .55, y)
        ..close();
      canvas.drawPath(path, Paint()..color = colors[1]);
      canvas.drawPath(path, edge..strokeWidth = 1.8);
    }

    if (level >= 2) spark(14, 14, 5);
    if (level >= 4) spark(52, 8, 6);
    if (level == 5) {
      spark(5, 32, 6);
      spark(58, 49, 5);
      spark(18, 4, 3);
    }
  }

  @override
  bool shouldRepaint(_Fire old) => level != old.level;
}
