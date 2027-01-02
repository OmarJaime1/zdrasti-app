import 'package:flutter/material.dart';
import 'map_graph.dart';
import 'scene.dart';

/// Schematic artwork in a 600 by 340 frame. Pins and controls use live widgets.
class MapTerrain extends CustomPainter {
  const MapTerrain(this.region, this.winter, this.dark, this.graph);
  final Region region;
  final MapGraph graph;
  final bool winter, dark;
  static const pine = Color(0xff326953),
      roof = Color(0xffb64c38),
      cream = Color(0xffffebbd),
      ink = Color(0xff533a30);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 600, size.height / 340);
    final paint = Paint();
    void shape(Path path, Color c) => canvas.drawPath(
      path,
      paint
        ..color = c
        ..style = PaintingStyle.fill,
    );
    void rect(double x, double y, double w, double h, Color c) =>
        canvas.drawRect(
          Rect.fromLTWH(x, y, w, h),
          paint
            ..color = c
            ..style = PaintingStyle.fill,
        );
    void dot(double x, double y, double r, Color c) => canvas.drawCircle(
      Offset(x, y),
      r,
      paint
        ..color = c
        ..style = PaintingStyle.fill,
    );
    void line(Path path, Color c, double width) => canvas.drawPath(
      path,
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = c,
    );
    void tree(double x, double y) {
      rect(x - 2, y, 4, 12, ink);
      dot(x, y - 5, 10, pine);
      dot(x - 2, y - 10, 7, winter ? Colors.white : const Color(0xff68945d));
    }

    void house(double x, double y) {
      rect(x, y, 32, 25, cream);
      rect(x + 7, y + 6, 6, 9, pine);
      rect(x + 19, y + 6, 6, 19, ink);
      shape(
        Path()
          ..moveTo(x - 5, y)
          ..relativeLineTo(21, -15)
          ..relativeLineTo(21, 15)
          ..close(),
        roof,
      );
    }

    final grass = winter ? const Color(0xffd1e4dc) : const Color(0xffbbd58e);
    if (region != Region.chapter) {
      rect(0, 0, 600, 340, const Color(0xff81c5cf));
      for (int i = 0; i < 9; i++) {
        final y = i * 39.0;
        line(
          Path()
            ..moveTo(0, y)
            ..relativeQuadraticBezierTo(130, 20, 280, 0)
            ..relativeQuadraticBezierTo(130, -20, 320, 0),
          const Color(0xffa7dde0),
          3,
        );
      }
      final border = Path()
        ..moveTo(44, 40)
        ..lineTo(76, 14)
        ..lineTo(90, 47)
        ..cubicTo(143, 37, 173, 68, 227, 54)
        ..quadraticBezierTo(280, 37, 326, 52)
        ..lineTo(405, 21)
        ..lineTo(450, 31)
        ..lineTo(483, 63)
        ..lineTo(554, 78)
        ..lineTo(533, 119)
        ..lineTo(499, 130)
        ..quadraticBezierTo(539, 170, 485, 192)
        ..lineTo(524, 245)
        ..lineTo(455, 227)
        ..lineTo(399, 270)
        ..lineTo(366, 260)
        ..lineTo(327, 303)
        ..lineTo(273, 286)
        ..lineTo(231, 302)
        ..lineTo(181, 280)
        ..lineTo(98, 306)
        ..lineTo(73, 265)
        ..lineTo(87, 218)
        ..lineTo(42, 191)
        ..lineTo(74, 154)
        ..lineTo(49, 120)
        ..lineTo(66, 86)
        ..close();
      canvas.save();
      canvas.translate(0, 8);
      shape(border, const Color(0xff527e6a));
      canvas.restore();
      shape(border, grass);
      line(border, cream, 5);
      canvas.save();
      canvas.clipPath(border);
      line(
        Path()
          ..moveTo(35, 91)
          ..cubicTo(115, 28, 200, 95, 295, 58)
          ..lineTo(419, 27),
        const Color(0xff629cbe),
        6,
      );
      for (int i = 0; i < 10; i++) {
        final x = 102 + i * 38.0, y = 140 + (i % 3) * 10.0;
        shape(
          Path()
            ..moveTo(x - 30, y + 14)
            ..lineTo(x, y - 22)
            ..lineTo(x + 31, y + 14)
            ..close(),
          const Color(0xff709979),
        );
        shape(
          Path()
            ..moveTo(x - 11, y - 9)
            ..lineTo(x, y - 22)
            ..lineTo(x + 11, y - 9)
            ..close(),
          cream,
        );
      }
      if (region == Region.world) {
        line(
          Path()
            ..moveTo(114, 184)
            ..quadraticBezierTo(199, 267, 300, 241)
            ..quadraticBezierTo(442, 206, 486, 126),
          cream,
          9,
        );
        house(160, 172);
        house(193, 191);
        house(370, 202);
        house(415, 165);
      }
      for (final o in const [
        Offset(110, 95),
        Offset(141, 250),
        Offset(194, 216),
        Offset(312, 94),
        Offset(348, 216),
        Offset(460, 104),
        Offset(240, 263),
      ]) {
        tree(o.dx, o.dy);
        tree(o.dx + 16, o.dy + 7);
      }
      canvas.restore();
    } else {
      rect(0, 0, 600, 340, grass);
      canvas.save();
      canvas.scale(600 / 520, .68);
      SofiaScene(
        winter: winter,
        dark: dark,
      ).paint(canvas, const Size(520, 200));
      canvas.restore();
      line(
        Path()
          ..moveTo(0, 318)
          ..quadraticBezierTo(175, 290, 315, 307)
          ..quadraticBezierTo(450, 336, 600, 278),
        const Color(0xff70abbc),
        17,
      );
      for (final o in const [
        Offset(29, 167),
        Offset(156, 152),
        Offset(184, 155),
        Offset(366, 162),
        Offset(457, 181),
        Offset(567, 237),
        Offset(216, 277),
        Offset(393, 285),
        Offset(45, 286),
      ]) {
        tree(o.dx, o.dy);
      }
      // Courtyard, garden path and the puppy's bench.
      house(15, 143);
      house(58, 161);
      canvas.drawOval(
        const Rect.fromLTWH(146, 139, 166, 81),
        paint..color = winter ? Colors.white : const Color(0xff90b96d),
      );
      line(
        Path()
          ..moveTo(167, 193)
          ..quadraticBezierTo(190, 164, 258, 186),
        cream,
        7,
      );
      tree(163, 175);
      tree(273, 147);
      tree(295, 161);
      rect(193, 149, 3, 18, ink);
      rect(221, 149, 3, 18, ink);
      rect(189, 148, 39, 6, roof);
      rect(189, 157, 39, 4, ink);
      for (final x in [151.0, 170.0, 237.0, 296.0]) {
        dot(x, 183, 3, cream);
        dot(x + 4, 186, 2, roof);
      }
      // Guardian gate with twin towers and a golden bell.
      for (final x in [451.0, 557.0]) {
        rect(x, 82, 24, 51, cream);
        rect(x + 7, 96, 10, 19, pine);
        shape(
          Path()
            ..moveTo(x - 4, 82)
            ..relativeLineTo(16, -24)
            ..relativeLineTo(16, 24)
            ..close(),
          roof,
        );
      }
      rect(475, 77, 82, 7, ink);
      dot(516, 80, 10, const Color(0xffffb433));
      rect(503, 85, 26, 4, ink);
      // Metro entrance, rails and saffron tram.
      rect(23, 210, 48, 42, ink);
      rect(29, 215, 36, 37, const Color(0xff548998));
      for (int i = 0; i < 4; i++) {
        rect(29, 231 + i * 6.0, 36, 3, cream);
      }
      rect(17, 203, 60, 10, roof);
      for (final y in [183.0, 191.0]) {
        rect(309, y, 148, 3, ink);
      }
      rect(334, 146, 86, 33, const Color(0xffefac37));
      rect(330, 141, 94, 6, roof);
      for (int i = 0; i < 5; i++) {
        rect(339 + i * 16.0, 151, 12, 14, pine);
      }
      dot(350, 181, 6, ink);
      dot(404, 181, 6, ink);
      // Bakery with striped awning and a loaf above the door.
      house(527, 162);
      rect(510, 178, 73, 42, cream);
      rect(520, 195, 18, 25, ink);
      rect(546, 192, 27, 19, pine);
      for (int i = 0; i < 8; i++) {
        rect(506 + i * 10.0, 172, 10, 12, i.isEven ? roof : Colors.white);
      }
      canvas.drawOval(
        const Rect.fromLTWH(528, 152, 38, 16),
        paint..color = const Color(0xffe6a543),
      );
      for (final x in [538.0, 547.0, 556.0]) {
        rect(x, 154, 3, 8, cream);
      }
      for (final n in graph.inRegion(region)) {
        if (n.from == null) continue;
        final start = graph.nodes[n.from]!.position;
        final path = Path()..moveTo(start.dx * 600, start.dy * 340);
        if (n.bend case final bend?) {
          path.lineTo(bend.dx * 600, bend.dy * 340);
        }
        path.lineTo(n.position.dx * 600, n.position.dy * 340);
        line(path, const Color(0xffc28f65), 20);
        line(path, cream, 14);
      }
    }
    if (dark) rect(0, 0, 600, 340, const Color(0x30212e46));
    canvas.restore();
  }

  @override
  bool shouldRepaint(MapTerrain old) =>
      graph != old.graph ||
      region != old.region ||
      winter != old.winter ||
      dark != old.dark;
}
