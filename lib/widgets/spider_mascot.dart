import 'dart:math' as math;

import 'package:flutter/material.dart';

/// How the spider feels.
enum SpiderMood { happy, sad }

/// ITBrain's mascot: a cute, fuzzy robot spider with a thick outline, drawn
/// entirely in code (no image files). When happy it hops, bobs its head and
/// waves one leg. When sad it stays put with a drooping head. It stays still
/// if the device has animations turned off.
class SpiderMascot extends StatefulWidget {
  final double size;
  final SpiderMood mood;
  final bool animate;

  const SpiderMascot({
    super.key,
    this.size = 140,
    this.mood = SpiderMood.happy,
    this.animate = true,
  });

  @override
  State<SpiderMascot> createState() => _SpiderMascotState();
}

class _SpiderMascotState extends State<SpiderMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _controller.repeat();
  }

  @override
  void didUpdateWidget(SpiderMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.animate && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = !widget.animate || MediaQuery.of(context).disableAnimations;
    if (still) {
      return CustomPaint(
        size: Size.square(widget.size),
        painter: _SpiderPainter(0.0, widget.mood),
      );
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => CustomPaint(
        size: Size.square(widget.size),
        painter: _SpiderPainter(_controller.value, widget.mood),
      ),
    );
  }
}

class _SpiderPainter extends CustomPainter {
  final double t; // 0..1, one full animation cycle
  final SpiderMood mood;

  _SpiderPainter(this.t, this.mood);

  static const Color navy = Color(0xFF131C26);
  static const Color blue = Color(0xFF5A9FE8);
  static const Color legBlue = Color(0xFF4A8BD6);
  static const Color softBlue = Color(0xFF7DB7F5);
  static const Color pale = Color(0xFFDCEBFB);
  static const Color mint = Color(0xFF4CAF82);
  static const Color amber = Color(0xFFFFB547);
  static const Color lavender = Color(0xFFB9A7F5);
  static const Color coral = Color(0xFFE57373);

  // Back legs on the right side: hipX, hipY, kneeX, kneeY, footX, footY
  // (200 x 200 space). The left side is a mirror image. The front legs are
  // drawn separately, in front of the face.
  static const List<List<double>> _legs = [
    [138, 98, 172, 92, 184, 120],
    [146, 108, 180, 108, 186, 138],
    [144, 120, 176, 134, 176, 162],
  ];

  /// The dark outline that gives the spider its sticker look.
  Paint _outline([double width = 4]) => Paint()
    ..color = navy
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final sad = mood == SpiderMood.sad;
    const tau = math.pi * 2;

    // Animation values.
    final hop = sad ? 0.0 : math.sin(math.pi * ((t * 2) % 1.0)); // 0..1
    final lift = 18.0 * hop;
    final squash = sad ? 0.0 : math.pow(1 - hop, 8).toDouble() * 0.06;
    final bob = sad ? 0.0 : math.sin(t * tau * 4);
    final tilt = sad ? -0.08 : 0.05 * math.sin(t * tau * 2);
    final wave = math.sin(t * tau * 6);
    final blink = (t > 0.88 && t < 0.93) ? 0.12 : 1.0;

    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);

    // Shadow on the ground (shrinks while the spider is in the air).
    final shadowScale = 1 - 0.25 * hop;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(100, 177),
        width: 120 * shadowScale,
        height: 14 * shadowScale,
      ),
      Paint()..color = navy.withValues(alpha: 0.12),
    );

    // Lift and squash the whole spider (slightly smaller, so a jump fits).
    canvas.translate(0, -lift);
    canvas.translate(100, 172);
    canvas.scale((1 + squash) * 0.92, (1 - squash) * 0.92);
    canvas.translate(-100, -172);

    _drawLegs(canvas, sad: sad, hop: hop);

    // Fuzzy back body with the antenna. It moves a little against the head.
    canvas.save();
    canvas.translate(0, -bob * 1.5);
    _drawBackBody(canvas, bob);
    canvas.restore();

    // Face and paws: bob and tilt.
    canvas.save();
    canvas.translate(0, bob * 2.5);
    canvas.translate(100, 150);
    canvas.rotate(tilt);
    canvas.translate(-100, -150);
    _drawFace(canvas, sad: sad, hop: hop, blink: blink);
    _drawFrontLegs(canvas, sad: sad, hop: hop, wave: wave);
    canvas.restore();

    canvas.restore();
  }

  /// A round shape with a fuzzy, scalloped edge.
  Path _fuzzy(Offset c, double r, {double amp = 3.2, int bumps = 15}) {
    final path = Path();
    const steps = 150;
    for (var i = 0; i <= steps; i++) {
      final a = i / steps * math.pi * 2;
      final rr = r + amp * math.sin(a * bumps).abs() - amp / 2;
      final p = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  void _blob(Canvas canvas, Path path, Rect bounds, Color light, Color dark) {
    canvas.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.5),
          colors: [light, dark],
        ).createShader(bounds),
    );
    canvas.drawPath(path, _outline());
  }

  /// One chunky leg: a dark outline with a blue fill on top.
  void _strokeLeg(Canvas canvas, Offset hip, Offset knee, Offset foot) {
    final path = Path()
      ..moveTo(hip.dx, hip.dy)
      ..lineTo(knee.dx, knee.dy)
      ..lineTo(foot.dx, foot.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 15
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = legBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// The three back legs on each side, behind the body.
  void _drawLegs(Canvas canvas, {required bool sad, required double hop}) {
    for (var side = 0; side < 2; side++) {
      final mirror = side == 1;
      for (final l in _legs) {
        var hip = Offset(l[0], l[1]);
        var knee = Offset(l[2], l[3]);
        var foot = Offset(l[4], l[5]);
        if (sad) {
          knee = knee.translate(0, 8);
          foot = Offset(foot.dx - (foot.dx - 100) * 0.1, foot.dy);
        } else {
          // Tuck the feet in a little while jumping.
          foot = Offset.lerp(foot, knee, 0.18 * hop)!;
        }
        if (mirror) {
          hip = Offset(200 - hip.dx, hip.dy);
          knee = Offset(200 - knee.dx, knee.dy);
          foot = Offset(200 - foot.dx, foot.dy);
        }
        _strokeLeg(canvas, hip, knee, foot);
      }
    }
  }

  /// The two front legs, in front of the face. The right one waves.
  void _drawFrontLegs(Canvas canvas,
      {required bool sad, required double hop, required double wave}) {
    for (var side = 0; side < 2; side++) {
      final mirror = side == 1;
      var hip = const Offset(136, 138);
      var knee = const Offset(166, 142);
      var foot = const Offset(170, 164);
      if (!mirror && !sad) {
        // Raised leg: out to the side, then the lower part waves.
        knee = const Offset(170, 116);
        final a = -math.pi / 2 + 0.2 + 0.6 * wave;
        foot = knee + Offset(math.cos(a), math.sin(a)) * 38;
      } else if (sad) {
        knee = knee.translate(0, 4);
      } else {
        foot = Offset.lerp(foot, knee, 0.18 * hop)!;
      }
      if (mirror) {
        hip = Offset(200 - hip.dx, hip.dy);
        knee = Offset(200 - knee.dx, knee.dy);
        foot = Offset(200 - foot.dx, foot.dy);
      }
      _strokeLeg(canvas, hip, knee, foot);
    }
  }

  void _drawBackBody(Canvas canvas, double bob) {
    // Antenna with a bulb that swings.
    final tip = Offset(100 + 5 * math.sin(bob * 1.3 - 1), 22);
    canvas.drawLine(const Offset(100, 40), tip, _outline(3.5));
    canvas.drawCircle(tip, 7, Paint()..color = amber);
    canvas.drawCircle(tip, 7, _outline(3));
    canvas.drawCircle(
        tip.translate(-2.2, -2.2), 2, Paint()..color = Colors.white);

    // Big fuzzy back.
    const c = Offset(100, 88);
    final rect = Rect.fromCircle(center: c, radius: 52);
    _blob(canvas, _fuzzy(c, 50, amp: 4, bumps: 16), rect, softBlue, blue);

    // Panel seams and bolts, so it is clearly a robot.
    final seam = Paint()
      ..color = navy.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCenter(center: c, width: 70, height: 56),
        1.15 * math.pi, 0.7 * math.pi, false, seam);
    canvas.drawArc(Rect.fromCenter(center: c, width: 46, height: 34),
        1.2 * math.pi, 0.6 * math.pi, false, seam);
    for (final x in const [66.0, 134.0]) {
      canvas.drawCircle(Offset(x, 66), 5, Paint()..color = lavender);
      canvas.drawCircle(Offset(x, 66), 5, _outline(2.5));
    }
  }

  void _drawFace(Canvas canvas,
      {required bool sad, required double hop, required double blink}) {
    const c = Offset(100, 118);
    final rect = Rect.fromCircle(center: c, radius: 40);
    _blob(canvas, _fuzzy(c, 38, amp: 3, bumps: 13), rect, pale, softBlue);

    // Cheeks.
    for (final x in const [68.0, 132.0]) {
      canvas.drawCircle(Offset(x, 129), 6,
          Paint()..color = coral.withValues(alpha: 0.5));
    }

    // Eyes: two big glossy ones and two smaller ones.
    _eye(canvas, const Offset(84, 114), 12.5, blink);
    _eye(canvas, const Offset(116, 114), 12.5, blink);
    _eye(canvas, const Offset(65, 104), 6.5, blink);
    _eye(canvas, const Offset(135, 104), 6.5, blink);

    _drawFangs(canvas, sad: sad);

    final mouth = _outline(3);
    if (sad) {
      // Worried eyebrows, a tear and a frown.
      canvas.drawLine(const Offset(72, 94), const Offset(88, 90), mouth);
      canvas.drawLine(const Offset(128, 94), const Offset(112, 90), mouth);
      final tear = Path()
        ..moveTo(98, 128)
        ..quadraticBezierTo(103, 135, 98, 140)
        ..quadraticBezierTo(93, 135, 98, 128);
      canvas.drawPath(tear, Paint()..color = blue);
      canvas.drawArc(
          Rect.fromCenter(center: const Offset(100, 144), width: 14, height: 8),
          1.15 * math.pi,
          0.7 * math.pi,
          false,
          mouth);
      return;
    }

    // Mouth: open in the air, a small smile on the ground.
    final m =
        Rect.fromCenter(center: const Offset(100, 136), width: 16, height: 11);
    if (hop > 0.5) {
      final open = Path()
        ..addArc(m, 0, math.pi)
        ..close();
      canvas.drawPath(open, Paint()..color = coral);
      canvas.drawPath(open, _outline(2.5));
    } else {
      canvas.drawArc(m, 0.15 * math.pi, 0.7 * math.pi, false, mouth);
    }
  }

  void _eye(Canvas canvas, Offset c, double r, double blink) {
    canvas.drawOval(
      Rect.fromCenter(center: c, width: r * 2, height: r * 2 * blink),
      Paint()..color = navy,
    );
    if (blink < 0.5) return;
    canvas.drawArc(
      Rect.fromCenter(center: c, width: r * 1.4, height: r * 1.4),
      0.2 * math.pi,
      0.6 * math.pi,
      false,
      Paint()
        ..color = mint
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.16
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c.translate(-r * 0.3, -r * 0.32), r * 0.3,
        Paint()..color = Colors.white);
    canvas.drawCircle(c.translate(r * 0.32, r * 0.3), r * 0.15,
        Paint()..color = Colors.white);
  }

  /// Two little fangs hanging under the mouth.
  void _drawFangs(Canvas canvas, {required bool sad}) {
    final top = sad ? 146.0 : 139.0;
    final h = sad ? 8.0 : 10.0;
    for (final x in const [93.0, 107.0]) {
      final fang = Path()
        ..moveTo(x - 3.6, top)
        ..lineTo(x + 3.6, top)
        ..lineTo(x, top + h)
        ..close();
      canvas.drawPath(fang, Paint()..color = Colors.white);
      canvas.drawPath(fang, _outline(2.4));
    }
  }

  @override
  bool shouldRepaint(_SpiderPainter old) => old.t != t || old.mood != mood;
}
