import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'kuker_state.dart';

/// All attachments use the same square model, including the compact lesson view.
abstract final class Rig {
  static const size = 260.0;
  static const neck = Offset(130, 152),
      crown = Offset(130, 63),
      shoulder = Offset(189, 166),
      bell = Offset(130, 194),
      bag = Offset(77, 192);
}

class KukerArt extends StatelessWidget {
  const KukerArt({
    super.key,
    required this.pose,
    required this.outfit,
    required this.cap,
    required this.reduced,
    required this.sequence,
  });
  final Pose pose;
  final Outfit outfit;
  final bool cap, reduced;
  final int sequence;

  @override
  Widget build(BuildContext context) {
    final resting = pose == Pose.idle || pose == Pose.sleepy;
    // A bounded pair of breaths avoids an invisible perpetual ticker in a scroll view.
    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 1,
        child: reduced
            ? CustomPaint(painter: _Painter(pose, outfit, cap, 0))
            : TweenAnimationBuilder<double>(
                key: ValueKey((sequence, pose, reduced)),
                duration: resting
                    ? const Duration(seconds: 5)
                    : KukerController.duration,
                tween: Tween(begin: 0, end: 1),
                builder: (_, phase, child) =>
                    CustomPaint(painter: _Painter(pose, outfit, cap, phase)),
              ),
      ),
    );
  }
}

/// Static swatch, independent of the live companion's temporary cap.
class HeadwearSample extends CustomPainter {
  HeadwearSample(this.outfit);
  final Outfit outfit;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * .8);
    canvas.scale(size.width / 110);
    (_Painter(Pose.idle, outfit, false, 0)..c = canvas).headwear();
    canvas.restore();
  }

  @override
  bool shouldRepaint(HeadwearSample oldDelegate) =>
      oldDelegate.outfit != outfit;
}

class _Painter extends CustomPainter {
  _Painter(this.pose, this.outfit, this.cap, this.phase);
  final Pose pose;
  final Outfit outfit;
  final bool cap;
  final double phase;
  static const ink = Color(0xff532e23),
      brown = Color(0xff965231),
      gold = Color(0xffffbf38),
      blush = Color(0xffef8881),
      white = Color(0xfffff8dd);
  late Canvas c;
  final brush = Paint()
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  Color get fur =>
      outfit.fur == Variant.cream ? white : const Color(0xffc98453);
  Color get sash => outfit.sash == Variant.sofiaGold
      ? gold
      : outfit.sash == Variant.spring
      ? white
      : outfit.sash == Variant.red
      ? const Color(0xffc43637)
      : const Color(0xff167d79);
  double get cycle => math.sin(phase * 4 * math.pi);

  void draw(Path path, Color? color, [double weight = 4]) {
    if (color != null) {
      c.drawPath(
        path,
        brush
          ..style = PaintingStyle.fill
          ..color = color,
      );
    }
    if (weight > 0) {
      c.drawPath(
        path,
        brush
          ..style = PaintingStyle.stroke
          ..strokeWidth = weight
          ..color = ink,
      );
    }
  }

  void oval(
    double x,
    double y,
    double rx,
    double ry,
    Color color, [
    double weight = 4,
  ]) => draw(
    Path()..addOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    ),
    color,
    weight,
  );
  void pivot(Offset origin, double angle, VoidCallback paint) {
    c.save();
    c.translate(origin.dx, origin.dy);
    c.rotate(angle);
    paint();
    c.restore();
  }

  void mirror(VoidCallback paint) {
    paint();
    c.save();
    c.translate(Rig.size, 0);
    c.scale(-1, 1);
    paint();
    c.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    c.save();
    final scale = size.shortestSide / Rig.size;
    c.translate(
      (size.width - size.shortestSide) / 2,
      (size.height - size.shortestSide) / 2,
    );
    c.scale(scale);
    oval(130, 232, 82, 10, const Color(0x25512e1d), 0);
    final happy = pose == Pose.happy;
    c.translate(0, happy ? -12 * cycle.abs() : -2 * cycle);
    // Rear layer and feet.
    mirror(() => oval(99, 220, 19, 14, brown));
    oval(130, 170, 62, 54, fur);
    draw(
      Path()
        ..moveTo(169, 143)
        ..lineTo(88, 209)
        ..lineTo(80, 199)
        ..lineTo(161, 134)
        ..close(),
      brown,
      3,
    );
    draw(
      Path()
        ..moveTo(68, 173)
        ..quadraticBezierTo(130, 188, 192, 173)
        ..lineTo(189, 194)
        ..quadraticBezierTo(130, 210, 71, 194)
        ..close(),
      sash,
    );
    for (int i = -3; i <= 3; i++) {
      final x = 130 + i * 16.0, y = 191 - i * i * .6;
      if (outfit.sash == Variant.spring) {
        draw(
          Path()
            ..moveTo(x - 3, y - 8)
            ..relativeLineTo(8, 0)
            ..relativeLineTo(-6, 15)
            ..relativeLineTo(-8, 0)
            ..close(),
          const Color(0xffbf2140),
          0,
        );
        continue;
      }
      draw(
        Path()
          ..moveTo(x, y - 5)
          ..relativeLineTo(5, 5)
          ..relativeLineTo(-5, 5)
          ..relativeLineTo(-5, -5)
          ..close(),
        outfit.sash == Variant.sofiaGold ? brown : white,
        0,
      );
    }
    pivot(Rig.bag, -.15, () {
      draw(
        Path()..addRRect(
          RRect.fromLTRBR(-21, -15, 21, 19, const Radius.circular(9)),
        ),
        brown,
      );
      draw(
        Path()
          ..moveTo(-21, -12)
          ..quadraticBezierTo(0, 14, 21, -12)
          ..lineTo(21, -17)
          ..lineTo(-21, -17)
          ..close(),
        const Color(0xffe3994c),
        3,
      );
      oval(0, 1, 4, 4, gold, 2);
    });
    pivot(Rig.bell, cycle * .16, () {
      oval(0, 15, 5, 5, brown, 3);
      draw(
        Path()
          ..moveTo(-14, 12)
          ..quadraticBezierTo(-10, 6, -10, -1)
          ..cubicTo(-9, -16, 9, -16, 10, -1)
          ..quadraticBezierTo(10, 6, 14, 12)
          ..close(),
        gold,
        3,
      );
      oval(-4, -2, 2, 4, white, 0);
    });
    pivot(
      Rig.neck,
      switch (pose) {
        Pose.thinking => -.13,
        Pose.encourage => .1 + cycle * .04,
        Pose.sleepy => .07,
        _ => 0,
      },
      () {
        c.translate(-Rig.neck.dx, -Rig.neck.dy);
        mirror(horn);
        face();
        pivot(Rig.crown, 0, headwear);
      },
    );
    // Paws rotate from the shoulder independently of the face.
    pivot(Rig.shoulder, switch (pose) {
      Pose.wave => -2.45 + .45 * cycle,
      Pose.happy || Pose.wake => -2.25,
      Pose.thinking => 1.35,
      Pose.encourage => .85,
      _ => -.42,
    }, paw);
    pivot(const Offset(71, 166), happy || pose == Pose.wake ? 2.25 : .42, paw);
    if (happy || pose == Pose.wake) {
      mirror(() => spark(28, 85 + cycle * 4));
    } else if (pose == Pose.thinking) {
      oval(215, 75, 5, 5, white, 3);
      oval(230, 56, 9, 9, white, 3);
    }
    c.restore();
  }

  void paw() {
    oval(0, 15, 14, 22, fur);
    oval(0, 25, 11, 10, brown, 3);
  }

  void horn() {
    draw(
      Path()
        ..moveTo(94, 77)
        ..cubicTo(53, 76, 41, 46, 57, 24)
        ..cubicTo(17, 35, 18, 106, 82, 107)
        ..close(),
      brown,
    );
    draw(
      Path()
        ..moveTo(32, 56)
        ..quadraticBezierTo(41, 58, 50, 51)
        ..moveTo(37, 77)
        ..lineTo(55, 67)
        ..moveTo(52, 94)
        ..lineTo(68, 76),
      null,
      3,
    );
  }

  void face() {
    draw(
      Path()
        ..moveTo(130, 48)
        ..quadraticBezierTo(156, 37, 169, 58)
        ..quadraticBezierTo(199, 55, 201, 82)
        ..quadraticBezierTo(228, 92, 213, 117)
        ..quadraticBezierTo(227, 141, 197, 151)
        ..quadraticBezierTo(193, 175, 164, 168)
        ..quadraticBezierTo(150, 185, 130, 173)
        ..quadraticBezierTo(110, 185, 96, 168)
        ..quadraticBezierTo(67, 175, 63, 151)
        ..quadraticBezierTo(33, 141, 47, 117)
        ..quadraticBezierTo(32, 92, 59, 82)
        ..quadraticBezierTo(61, 55, 91, 58)
        ..quadraticBezierTo(104, 37, 130, 48)
        ..close(),
      fur,
    );
    oval(130, 119, 70, 46, const Color(0xffffe7bf), 0);
    final closed =
        pose == Pose.sleepy ||
        (pose == Pose.idle && (phase - .53).abs() < .018);
    mirror(() {
      oval(81, 132, 11, 6, blush, 0);
      if (closed || pose == Pose.happy || pose == Pose.encourage) {
        draw(
          Path()
            ..moveTo(87, 114)
            ..quadraticBezierTo(96, closed ? 125 : 99, 105, 114),
          null,
          5,
        );
      } else {
        final x = pose == Pose.thinking ? 100.0 : 96.0;
        oval(
          x,
          pose == Pose.thinking ? 107 : 113,
          9,
          pose == Pose.wake ? 15 : 12,
          ink,
          0,
        );
        oval(x - 3, 108, 3, 3, Colors.white, 0);
      }
    });
    if (pose == Pose.happy || pose == Pose.wake) {
      draw(
        Path()
          ..moveTo(117, 128)
          ..lineTo(143, 128)
          ..cubicTo(141, 150, 119, 150, 117, 128),
        blush,
        3,
      );
    } else if (pose == Pose.sleepy || pose == Pose.thinking) {
      oval(130, 133, 5, pose == Pose.sleepy ? 6 : 3, ink, 0);
    } else {
      draw(
        Path()
          ..moveTo(119, 129)
          ..quadraticBezierTo(130, 141, 141, 129),
        null,
        4,
      );
    }
  }

  void headwear() {
    if (cap) {
      draw(
        Path()
          ..moveTo(-53, 2)
          ..cubicTo(-43, -58, 51, -66, 78, -22)
          ..quadraticBezierTo(58, -29, 51, 3)
          ..close(),
        const Color(0xff7367bd),
      );
      oval(79, -20, 11, 11, white);
      draw(
        Path()..addRRect(
          RRect.fromLTRBR(-57, -6, 57, 10, const Radius.circular(8)),
        ),
        white,
      );
      spark(4, -25);
    } else if (outfit.head == Variant.winter) {
      oval(0, -43, 12, 11, white);
      draw(
        Path()
          ..moveTo(-44, 0)
          ..cubicTo(-44, -57, 44, -57, 44, 0)
          ..close(),
        const Color(0xff326b98),
      );
      draw(
        Path()..addRRect(
          RRect.fromLTRBR(-47, -12, 47, 6, const Radius.circular(7)),
        ),
        const Color(0xffa6e4ed),
      );
      for (int i = -3; i <= 3; i++) {
        oval(i * 11, -3, 2, 5, white, 0);
      }
    } else if (outfit.head == Variant.hat) {
      draw(
        Path()
          ..moveTo(-39, 0)
          ..lineTo(-33, -26)
          ..quadraticBezierTo(-30, -41, 0, -34)
          ..quadraticBezierTo(30, -41, 33, -26)
          ..lineTo(39, 0)
          ..close(),
        const Color(0xff275743),
      );
      draw(
        Path()..addRRect(
          RRect.fromLTRBR(-48, -10, 48, 4, const Radius.circular(7)),
        ),
        sash,
      );
      oval(21, -5, 6, 6, gold, 2);
    }
  }

  void spark(double x, double y) {
    draw(
      Path()
        ..moveTo(x, y - 12)
        ..relativeLineTo(4, 8)
        ..relativeLineTo(7, 4)
        ..relativeLineTo(-7, 4)
        ..relativeLineTo(-4, 8)
        ..relativeLineTo(-4, -8)
        ..relativeLineTo(-7, -4)
        ..relativeLineTo(7, -4)
        ..close(),
      gold,
      2,
    );
  }

  @override
  bool shouldRepaint(_Painter old) =>
      pose != old.pose ||
      phase != old.phase ||
      cap != old.cap ||
      outfit != old.outfit;
}
