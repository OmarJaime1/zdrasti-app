import 'package:flutter/material.dart';
import 'theme.dart';

/// Decorative postcard only. Navigation and lesson state live outside the art.
class SofiaScene extends CustomPainter {
  const SofiaScene({required this.winter, required this.dark});
  final bool winter, dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 520, size.height / 200);
    final brush = Paint();
    void box(double x, double y, double w, double h, Color c) =>
        canvas.drawRect(Rect.fromLTWH(x, y, w, h), brush..color = c);
    void dot(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x, y), r, brush..color = c);
    void fill(Path p, Color c) => canvas.drawPath(p, brush..color = c);
    const cream = Color(0xffffebbd),
        tile = Color(0xffbe5941),
        pine = Color(0xff215647),
        shadow = Color(0xff173e3b);
    final sky = dark
        ? const Color(0xff33485c)
        : winter
        ? const Color(0xffc6e4ec)
        : const Color(0xffffdca0);
    box(0, 0, 520, 200, sky);
    dot(394, 55, 33, dark ? cream : const Color(0xfffff2cb));
    fill(
      Path()
        ..moveTo(0, 93)
        ..lineTo(88, 46)
        ..lineTo(118, 58)
        ..lineTo(175, 31)
        ..lineTo(268, 92)
        ..lineTo(356, 72)
        ..lineTo(399, 86)
        ..lineTo(520, 38)
        ..lineTo(520, 200)
        ..lineTo(0, 200),
      winter ? const Color(0xffa4bac8) : const Color(0xffbc987f),
    );
    fill(
      Path()
        ..moveTo(0, 62)
        ..quadraticBezierTo(130, 131, 232, 95)
        ..quadraticBezierTo(330, 50, 520, 102)
        ..lineTo(520, 200)
        ..lineTo(0, 200),
      const Color(0xff779677),
    );
    for (int i = 0; i < 18; i++) {
      final x = i * 31.0, y = 120.0 + (i * 17) % 30;
      box(x, y, 31, 60, i.isEven ? cream : const Color(0xffe8b282));
      fill(
        Path()
          ..moveTo(x - 3, y)
          ..lineTo(x + 15, y - 16)
          ..lineTo(x + 34, y),
        winter ? Colors.white : tile,
      );
      for (final dx in [6, 18]) {
        box(x + dx, y + 9, 6, 12, pine);
      }
    }
    void dome(double x, double y, double r, Color roof) {
      dot(x, y, r, roof);
      box(x - r, y, r * 2, 176 - y, cream);
      box(x - r - 3, y, r * 2 + 6, 5, tile);
      for (int i = -1; i <= 1; i++) {
        final cx = x + i * r * .6;
        dot(cx, y + 16, r * .12, shadow);
        box(cx - r * .12, y + 16, r * .24, 20, shadow);
      }
      box(x - 1, y - r - 10, 2, 11, shadow);
      dot(x, y - r - 10, 3, Palette.gold);
    }

    dome(262, 81, 39, Palette.gold);
    dome(212, 124, 27, pine);
    dome(312, 124, 27, pine);
    dome(262, 140, 35, pine);
    dome(165, 90, 18, Palette.gold);
    for (int i = 0; i < 25; i++) {
      dot(i * 23.0, 198 - (i * 13) % 22, 24, i.isEven ? pine : shadow);
    }
    for (final x in [18.0, 60.0, 432.0, 479.0, 505.0]) {
      final y = 45 + x % 65;
      fill(
        Path()
          ..moveTo(x - 38, 200)
          ..lineTo(x, y)
          ..lineTo(x + 38, 200),
        shadow,
      );
    }
    if (winter) {
      for (int i = 0; i < 42; i++) {
        dot((i * 97) % 520.0, (i * 31) % 182.0, 2, Colors.white);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SofiaScene old) =>
      winter != old.winter || dark != old.dark;
}
