import 'dart:math' as math;

import 'package:flutter/material.dart';

/// How the spider feels. Every mood has its own animation.
enum SpiderMood {
  /// Calm and friendly: breathing, blinking. The default.
  happy,

  /// Hops constantly. Use it while loading or waiting.
  loading,

  /// Waves one leg, hops and sparkles. A win.
  win,

  /// Quick happy hops with sparkles. A correct answer.
  cheer,

  /// Winces, shakes and sweats. A wrong answer.
  oops,

  /// Panics and shakes. Time is running out.
  hurry,

  /// Tilts its head, taps its chin, thought dots. Working out an answer.
  thinking,

  /// Shrugs with both front legs. A tie.
  tie,

  /// Drooping with a tear. A loss, or a banned account.
  sad,

  /// Eyes closed, floating Zs. Nothing to do here yet.
  sleepy,

  /// Question mark above its head. Errors and "not found".
  confused,
}

/// ITBrain's mascot: a cute fuzzy robot spider drawn entirely in code (no
/// image files). It stays still if the device has animations turned off.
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

enum _Eyes { open, wide, happy, closed, wince }

enum _Mouth { smile, open, frown, flat, wavy, gasp }

/// Everything that changes from one frame to the next.
class _Pose {
  double hop = 0; // 0..1, how high in a jump
  double lift = 0; // pixels off the ground
  double squash = 0; // landing squash
  double breathe = 0; // -1..1
  double bob = 0; // head up and down, -1..1
  double tilt = 0; // head tilt in radians
  double shake = 0; // sideways pixels
  double raiseR = 0; // right front leg: 0 rest .. 1 raised
  double swingR = 0; // -1..1, how it waves
  double raiseL = 0;
  double swingL = 0;
  double chin = 0; // right front leg taps the chin
  double droop = 0; // 0..1 legs sag
  double tuck = 0; // 0..1 feet pulled in while jumping
  double antenna = 0; // -1..1
  double bulb = 0; // -1..1
  double lookX = 0;
  double lookY = 0;
  double blink = 1;
  _Eyes eyes = _Eyes.open;
  _Mouth mouth = _Mouth.smile;
  bool brows = false;
  bool sparkles = false;
  bool tear = false;
  bool sweat = false;
  bool zzz = false;
  bool question = false;
  bool dots = false;
}

class _SpiderPainter extends CustomPainter {
  final double t; // 0..1, one full animation cycle
  final SpiderMood mood;

  _SpiderPainter(this.t, this.mood);

  static const Color navy = Color(0xFF131C26);
  static const Color blue = Color(0xFF5A9FE8);
  static const Color softBlue = Color(0xFF7DB7F5);
  static const Color paleFace = Color(0xFFEAF3FF);
  static const Color faceBlue = Color(0xFF9CC7F5);
  static const Color legBlue = Color(0xFF2F6BD6);
  static const Color eyeGreen = Color(0xFF3E8F63);
  static const Color mint = Color(0xFF4CAF82);
  static const Color amber = Color(0xFFFFB547);
  static const Color lavender = Color(0xFFB9A7F5);
  static const Color coral = Color(0xFFE57373);

  // Back legs on the right: hipX, hipY, kneeX, kneeY, footX, footY
  // (200 x 200 space). The left side is a mirror image.
  static const List<List<double>> _legs = [
    [140, 100, 174, 90, 190, 134],
    [138, 111, 176, 114, 186, 164],
    [134, 123, 164, 138, 172, 172],
  ];

  /// The dark outline that gives the spider its sticker look.
  Paint _outline([double width = 2.4]) => Paint()
    ..color = navy
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  // ---------------------------------------------------------------- poses

  _Pose _pose() {
    const tau = math.pi * 2;
    double hopWave(int hops) => math.sin(math.pi * ((t * hops) % 1.0));
    // A short lift that is down most of the time (legs rest unless they pulse).
    double pulse(double x) =>
        math.pow(math.max(0.0, math.sin(x)), 3).toDouble();
    final p = _Pose()..blink = (t > 0.88 && t < 0.93) ? 0.12 : 1.0;

    switch (mood) {
      case SpiderMood.happy:
        {
          p.breathe = math.sin(t * tau);
          p.bob = 0.4 * math.sin(t * tau * 2);
          p.tilt = 0.03 * math.sin(t * tau);
          p.antenna = math.sin(t * tau * 2);
          break;
        }
      case SpiderMood.loading:
        {
          final hop = hopWave(3);
          p.hop = hop;
          p.lift = 16 * hop;
          p.squash = math.pow(1 - hop, 8).toDouble() * 0.06;
          p.tuck = hop;
          p.bob = math.sin(t * tau * 6);
          p.lookX = 2 * math.sin(t * tau);
          p.antenna = math.sin(t * tau * 3);
          p.bulb = math.sin(t * tau * 6);
          p.mouth = hop > 0.5 ? _Mouth.open : _Mouth.smile;
          break;
        }
      case SpiderMood.win:
        {
          final raw = hopWave(2);
          p.hop = raw * 0.75;
          p.lift = 14 * raw;
          p.squash = math.pow(1 - raw, 8).toDouble() * 0.05;
          p.tuck = raw * 0.6;
          p.bob = math.sin(t * tau * 4);
          p.raiseR = 1;
          p.swingR = math.sin(t * tau * 6);
          p.antenna = math.sin(t * tau * 4);
          p.bulb = math.sin(t * tau * 4);
          p.eyes = _Eyes.happy;
          p.mouth = _Mouth.open;
          p.sparkles = true;
          break;
        }
      case SpiderMood.cheer:
        {
          final hop = hopWave(3);
          p.hop = hop;
          p.lift = 16 * hop;
          p.squash = math.pow(1 - hop, 8).toDouble() * 0.06;
          p.tuck = hop;
          p.bob = math.sin(t * tau * 6);
          p.raiseL = pulse(t * tau * 3);
          p.raiseR = pulse(t * tau * 3 + math.pi);
          p.swingL = math.sin(t * tau * 6);
          p.swingR = math.sin(t * tau * 6 + 1);
          p.antenna = math.sin(t * tau * 3);
          p.eyes = _Eyes.happy;
          p.mouth = _Mouth.open;
          p.sparkles = true;
          break;
        }
      case SpiderMood.oops:
        {
          final decay = math.max(0.0, 1 - t * 2.5);
          p.shake = math.sin(t * tau * 12) * 3 * decay;
          p.breathe = math.sin(t * tau) * 0.5;
          p.tilt = 0.06 * math.sin(t * tau);
          p.droop = 0.4;
          p.antenna = -0.6;
          p.eyes = _Eyes.wince;
          p.mouth = _Mouth.wavy;
          p.sweat = true;
          break;
        }
      case SpiderMood.hurry:
        {
          p.shake = math.sin(t * tau * 24) * 1.6;
          p.lift = 2.5 * math.sin(t * tau * 12).abs();
          p.bob = math.sin(t * tau * 12);
          p.antenna = math.sin(t * tau * 12);
          p.bulb = math.sin(t * tau * 12);
          p.raiseR = pulse(t * tau * 8);
          p.raiseL = pulse(t * tau * 8 + 2.2);
          p.swingR = math.sin(t * tau * 12);
          p.swingL = math.sin(t * tau * 12 + 2);
          p.eyes = _Eyes.wide;
          p.mouth = _Mouth.gasp;
          p.brows = true;
          p.sweat = true;
          break;
        }
      case SpiderMood.thinking:
        {
          p.tilt = 0.09 + 0.02 * math.sin(t * tau * 2);
          p.bob = 0.3 * math.sin(t * tau * 2);
          p.breathe = math.sin(t * tau) * 0.5;
          p.lookX = 2;
          p.lookY = -2;
          p.chin = 1;
          p.antenna = math.sin(t * tau);
          p.mouth = _Mouth.flat;
          p.dots = true;
          break;
        }
      case SpiderMood.tie:
        {
          p.tilt = 0.07 * math.sin(t * tau * 2);
          p.bob = 0.3 * math.sin(t * tau * 2);
          p.breathe = math.sin(t * tau) * 0.5;
          p.raiseR = 0.7 * pulse(t * tau * 2);
          p.raiseL = 0.7 * pulse(t * tau * 2);
          p.swingR = 0.5;
          p.swingL = 0.5;
          p.lookX = 2 * math.sin(t * tau * 2);
          p.mouth = _Mouth.flat;
          break;
        }
      case SpiderMood.sad:
        {
          p.droop = 1;
          p.tilt = -0.08;
          p.breathe = math.sin(t * tau) * 0.6;
          p.lookY = 2;
          p.antenna = -0.8;
          p.mouth = _Mouth.frown;
          p.brows = true;
          p.tear = true;
          break;
        }
      case SpiderMood.sleepy:
        {
          p.droop = 0.6;
          p.tilt = 0.06;
          p.breathe = math.sin(t * tau) * 1.5;
          p.bob = 0.8 * math.sin(t * tau);
          p.antenna = -0.5;
          p.eyes = _Eyes.closed;
          p.mouth = _Mouth.flat;
          p.zzz = true;
          break;
        }
      case SpiderMood.confused:
        {
          p.tilt = 0.1 * math.sin(t * tau * 2);
          p.bob = 0.4 * math.sin(t * tau * 4);
          p.breathe = math.sin(t * tau) * 0.5;
          p.lookX = 2.5 * math.sin(t * tau * 2);
          p.antenna = math.sin(t * tau * 2);
          p.mouth = _Mouth.wavy;
          p.question = true;
          break;
        }
    }
    return p;
  }

  // ---------------------------------------------------------------- paint

  @override
  void paint(Canvas canvas, Size size) {
    final p = _pose();
    canvas.save();
    canvas.scale(size.width / 200, size.height / 200);

    // Shadow on the ground (shrinks while the spider is in the air).
    final shadowScale = 1 - 0.25 * p.hop;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(100 + p.shake, 179),
        width: 124 * shadowScale,
        height: 14 * shadowScale,
      ),
      Paint()..color = navy.withValues(alpha: 0.12),
    );

    // Lift, squash and shake the whole spider.
    final sq = p.squash + p.breathe * 0.012;
    canvas.translate(p.shake, -p.lift);
    canvas.translate(100, 172);
    canvas.scale((1 + sq) * 0.95, (1 - sq) * 0.95);
    canvas.translate(-100, -172);

    _drawBackLegs(canvas, p);
    _drawBackBody(canvas, p);

    // Face and front legs: bob and tilt together.
    canvas.save();
    canvas.translate(0, p.bob * 2.5);
    canvas.translate(100, 150);
    canvas.rotate(p.tilt);
    canvas.translate(-100, -150);
    // Front legs sit in front of the back but tuck behind the face.
    _drawFrontLegs(canvas, p, onTop: false);
    _drawFace(canvas, p);
    _drawFrontLegs(canvas, p, onTop: true); // only the chin-tapping leg
    canvas.restore();

    _drawExtras(canvas, p);
    canvas.restore();
  }

  /// A round shape with a fuzzy, scalloped edge.
  Path _fuzzy(Offset c, double r, {required double amp, required int bumps}) {
    final path = Path();
    const steps = 180;
    for (var i = 0; i <= steps; i++) {
      final a = i / steps * math.pi * 2;
      final rr = r + amp * math.sin(a * bumps).abs() - amp / 2;
      final pt = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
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
        ..strokeWidth = 12.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = legBlue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _drawBackLegs(Canvas canvas, _Pose p) {
    for (final mirror in const [false, true]) {
      for (final l in _legs) {
        var hip = Offset(l[0], l[1]);
        var knee = Offset(l[2], l[3]).translate(0, 8 * p.droop);
        var foot = Offset(l[4] - (l[4] - 100) * 0.1 * p.droop, l[5]);
        // Tuck the feet in a little while jumping.
        foot = Offset.lerp(foot, knee, 0.18 * p.tuck)!;
        if (mirror) {
          hip = Offset(200 - hip.dx, hip.dy);
          knee = Offset(200 - knee.dx, knee.dy);
          foot = Offset(200 - foot.dx, foot.dy);
        }
        _strokeLeg(canvas, hip, knee, foot);
      }
    }
  }

  void _drawBackBody(Canvas canvas, _Pose p) {
    // Antenna with a bulb that sways and pulses.
    final tip = Offset(97 + 6 * p.antenna, 38);
    canvas.drawLine(const Offset(100, 56), tip, _outline(2.4));
    final bulbR = 6.6 + 1.2 * p.bulb;
    canvas.drawCircle(tip, bulbR, Paint()..color = amber);
    canvas.drawCircle(tip, bulbR, _outline(2.4));
    canvas.drawCircle(tip.translate(-bulbR * 0.3, -bulbR * 0.3), bulbR * 0.28,
        Paint()..color = Colors.white);

    // Big fuzzy back.
    const c = Offset(100, 99);
    _blob(canvas, _fuzzy(c, 46, amp: 3.4, bumps: 30),
        Rect.fromCircle(center: c, radius: 50), softBlue, blue);

    // Panel seams and bolts, so it is clearly a robot.
    final seam = Paint()
      ..color = navy.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCenter(center: const Offset(100, 100), width: 76, height: 56),
        1.12 * math.pi, 0.76 * math.pi, false, seam);
    canvas.drawArc(Rect.fromCenter(center: const Offset(100, 100), width: 54, height: 38),
        1.15 * math.pi, 0.7 * math.pi, false, seam);
    for (final x in const [69.0, 131.0]) {
      canvas.drawCircle(Offset(x, 79), 4.6, Paint()..color = lavender);
      canvas.drawCircle(Offset(x, 79), 4.6, _outline(2));
    }
  }

  void _drawFace(Canvas canvas, _Pose p) {
    const c = Offset(100, 122);
    _blob(canvas, _fuzzy(c, 35, amp: 2.8, bumps: 24),
        Rect.fromCircle(center: c, radius: 38), paleFace, faceBlue);

    // Cheeks.
    for (final x in const [70.0, 130.0]) {
      canvas.drawCircle(Offset(x, 131), 6,
          Paint()..color = coral.withValues(alpha: 0.5));
    }

    _drawEyes(canvas, p);

    if (p.brows) {
      final brow = _outline(2.4);
      canvas.drawLine(const Offset(73, 103), const Offset(90, 98), brow);
      canvas.drawLine(const Offset(127, 103), const Offset(110, 98), brow);
    }

    _drawMouth(canvas, p);
    _drawFangs(canvas, p);

    if (p.tear) {
      final drop = 3 * ((t * 2) % 1.0);
      final tear = Path()
        ..moveTo(112, 129 + drop)
        ..quadraticBezierTo(116.5, 136 + drop, 112, 140 + drop)
        ..quadraticBezierTo(107.5, 136 + drop, 112, 129 + drop);
      canvas.drawPath(tear, Paint()..color = blue);
      canvas.drawPath(tear, _outline(1.4));
    }
  }

  // ------------------------------------------------------------------ eyes

  void _eye(Canvas canvas, Offset c, double r, _Pose p, {double grow = 1}) {
    final rr = r * grow;
    canvas.drawOval(
      Rect.fromCenter(center: c, width: rr * 2, height: rr * 2 * p.blink),
      Paint()..color = navy,
    );
    if (p.blink < 0.5) return;
    final look = Offset(p.lookX, p.lookY) * (rr / 11.3);
    canvas.drawArc(
      Rect.fromCenter(center: c + look, width: rr * 1.45, height: rr * 1.45),
      0.15 * math.pi,
      0.7 * math.pi,
      false,
      Paint()
        ..color = eyeGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = rr * 0.22
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c + look + Offset(-rr * 0.28, -rr * 0.3), rr * 0.3,
        Paint()..color = Colors.white);
    canvas.drawCircle(c + look + Offset(rr * 0.3, rr * 0.28), rr * 0.14,
        Paint()..color = Colors.white);
  }

  /// An eye drawn as a curve: "^" when [smile] is true, a sleeping arc if not.
  void _arcEye(Canvas canvas, Offset c, double s, {required bool smile}) {
    final path = Path();
    if (smile) {
      path
        ..moveTo(c.dx - 8 * s, c.dy + 4 * s)
        ..quadraticBezierTo(c.dx, c.dy - 10 * s, c.dx + 8 * s, c.dy + 4 * s);
    } else {
      path
        ..moveTo(c.dx - 8 * s, c.dy - 1 * s)
        ..quadraticBezierTo(c.dx, c.dy + 9 * s, c.dx + 8 * s, c.dy - 1 * s);
    }
    canvas.drawPath(path, _outline(3.2));
  }

  void _winceEye(Canvas canvas, Offset c, {required bool left}) {
    final d = left ? 1.0 : -1.0;
    final path = Path()
      ..moveTo(c.dx - 7 * d, c.dy - 7)
      ..lineTo(c.dx + 5 * d, c.dy)
      ..lineTo(c.dx - 7 * d, c.dy + 7);
    canvas.drawPath(path, _outline(3.2));
  }

  void _drawEyes(Canvas canvas, _Pose p) {
    const bigL = Offset(85, 117);
    const bigR = Offset(115, 117);
    const smallL = Offset(67, 110);
    const smallR = Offset(133, 109);
    switch (p.eyes) {
      case _Eyes.open:
        _eye(canvas, bigL, 11.3, p);
        _eye(canvas, bigR, 11.3, p);
        _eye(canvas, smallL, 5.9, p);
        _eye(canvas, smallR, 5.9, p);
        break;
      case _Eyes.wide:
        _eye(canvas, bigL, 11.3, p, grow: 1.12);
        _eye(canvas, bigR, 11.3, p, grow: 1.12);
        _eye(canvas, smallL, 5.9, p, grow: 1.15);
        _eye(canvas, smallR, 5.9, p, grow: 1.15);
        break;
      case _Eyes.happy:
        _arcEye(canvas, bigL, 1, smile: true);
        _arcEye(canvas, bigR, 1, smile: true);
        _eye(canvas, smallL, 5.9, p);
        _eye(canvas, smallR, 5.9, p);
        break;
      case _Eyes.closed:
        _arcEye(canvas, bigL, 1, smile: false);
        _arcEye(canvas, bigR, 1, smile: false);
        _arcEye(canvas, smallL, 0.5, smile: false);
        _arcEye(canvas, smallR, 0.5, smile: false);
        break;
      case _Eyes.wince:
        _winceEye(canvas, bigL, left: true);
        _winceEye(canvas, bigR, left: false);
        _eye(canvas, smallL, 5.9, p);
        _eye(canvas, smallR, 5.9, p);
        break;
    }
  }

  // ----------------------------------------------------------------- mouth

  void _drawMouth(Canvas canvas, _Pose p) {
    final line = _outline(2.2);
    switch (p.mouth) {
      case _Mouth.smile:
        canvas.drawArc(
            Rect.fromCenter(center: const Offset(100, 141), width: 13, height: 8),
            0.1 * math.pi,
            0.8 * math.pi,
            false,
            line);
        break;
      case _Mouth.open:
        final m =
            Rect.fromCenter(center: const Offset(100, 141), width: 15, height: 11);
        final open = Path()
          ..addArc(m, 0, math.pi)
          ..close();
        canvas.drawPath(open, Paint()..color = coral);
        canvas.drawPath(open, line);
        break;
      case _Mouth.frown:
        canvas.drawArc(
            Rect.fromCenter(center: const Offset(100, 146), width: 13, height: 8),
            1.1 * math.pi,
            0.8 * math.pi,
            false,
            line);
        break;
      case _Mouth.flat:
        canvas.drawLine(const Offset(94, 142), const Offset(106, 142), line);
        break;
      case _Mouth.wavy:
        final wave = Path()
          ..moveTo(91, 142)
          ..quadraticBezierTo(95.5, 137.5, 100, 142)
          ..quadraticBezierTo(104.5, 146.5, 109, 142);
        canvas.drawPath(wave, line);
        break;
      case _Mouth.gasp:
        final o = Rect.fromCenter(
            center: const Offset(100, 145), width: 9, height: 11);
        canvas.drawOval(o, Paint()..color = coral);
        canvas.drawOval(o, line);
        break;
    }
  }

  void _drawFangs(Canvas canvas, _Pose p) {
    if (p.mouth == _Mouth.gasp) return;
    final h = p.mouth == _Mouth.frown ? 7.0 : 9.0;
    for (final x in const [94.7, 106.4]) {
      final fang = Path()
        ..moveTo(x - 3.6, 140.5)
        ..lineTo(x + 3.6, 140.5)
        ..lineTo(x, 140.5 + h)
        ..close();
      canvas.drawPath(fang, Paint()..color = Colors.white);
      canvas.drawPath(fang, _outline(1.8));
    }
  }

  // ------------------------------------------------------------ front legs

  void _drawFrontLegs(Canvas canvas, _Pose p, {required bool onTop}) {
    for (final mirror in const [false, true]) {
      if ((!mirror && p.chin > 0) != onTop) continue;
      final raise = mirror ? p.raiseL : p.raiseR;
      final swing = mirror ? p.swingL : p.swingR;
      final chin = mirror ? 0.0 : p.chin;

      // Resting: the leg stands on the ground in front, like the others.
      var hip = const Offset(126, 136);
      var knee = const Offset(150, 152);
      var foot = const Offset(154, 177);
      final liftedHip =
          chin > 0 ? const Offset(146, 96) : const Offset(118, 126);

      if (raise > 0) {
        const raisedKnee = Offset(170, 88);
        final a = -math.pi / 2 + 0.25 + 0.55 * swing;
        final raisedFoot =
            raisedKnee + Offset(math.cos(a), math.sin(a)) * 40;
        hip = Offset.lerp(hip, liftedHip, raise)!;
        knee = Offset.lerp(knee, raisedKnee, raise)!;
        foot = Offset.lerp(foot, raisedFoot, raise)!;
      }
      if (chin > 0) {
        final tap = math.sin(t * math.pi * 2 * 4);
        hip = Offset.lerp(hip, liftedHip, chin)!;
        knee = Offset.lerp(knee, const Offset(160, 128), chin)!;
        foot = Offset.lerp(foot, Offset(124, 146 + tap * 2), chin)!;
      }
      if (p.droop > 0 && raise == 0 && chin == 0) {
        knee = knee.translate(2 * p.droop, 2 * p.droop);
        foot = foot.translate(4 * p.droop, 0);
      }

      if (mirror) {
        hip = Offset(200 - hip.dx, hip.dy);
        knee = Offset(200 - knee.dx, knee.dy);
        foot = Offset(200 - foot.dx, foot.dy);
      }
      _strokeLeg(canvas, hip, knee, foot);
    }
  }

  // ---------------------------------------------------------------- extras

  void _star(Canvas canvas, Offset c, double r, Color color) {
    if (r <= 0.2) return;
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = -math.pi / 2 + i * math.pi / 4;
      final rr = i.isEven ? r : r * 0.38;
      final pt = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _text(Canvas canvas, String s, Offset at, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  void _drawExtras(Canvas canvas, _Pose p) {
    if (p.sparkles) {
      const spots = [
        Offset(36, 58),
        Offset(166, 50),
        Offset(24, 110),
        Offset(178, 104),
      ];
      const colors = [amber, lavender, mint, amber];
      for (var i = 0; i < spots.length; i++) {
        final phase = (t * 2 + i * 0.25) % 1.0;
        _star(canvas, spots[i], 2 + 7 * math.sin(math.pi * phase), colors[i]);
      }
    }
    if (p.sweat) {
      final fall = (t * 3) % 1.0;
      final c = Offset(138, 92 + 16 * fall);
      final drop = Path()
        ..moveTo(c.dx, c.dy - 6)
        ..cubicTo(c.dx + 5, c.dy, c.dx + 4, c.dy + 5, c.dx, c.dy + 5)
        ..cubicTo(c.dx - 4, c.dy + 5, c.dx - 5, c.dy, c.dx, c.dy - 6);
      canvas.drawPath(
          drop, Paint()..color = softBlue.withValues(alpha: 1 - 0.7 * fall));
      canvas.drawPath(drop, _outline(1.2));
    }
    if (p.zzz) {
      const sizes = [10.0, 14.0, 18.0];
      const spots = [Offset(138, 70), Offset(150, 54), Offset(164, 36)];
      for (var i = 0; i < 3; i++) {
        final phase = (t + i * 0.25) % 1.0;
        final alpha = math.sin(math.pi * phase);
        _text(canvas, 'z', spots[i].translate(0, -8 * phase), sizes[i],
            navy.withValues(alpha: alpha));
      }
    }
    if (p.question) {
      final jump = 3 * math.sin(t * math.pi * 4).abs();
      _text(canvas, '?', Offset(150, 52 - jump), 36, amber);
    }
    if (p.dots) {
      const spots = [Offset(146, 72), Offset(155, 60), Offset(166, 44)];
      const radii = [2.4, 3.4, 5.0];
      for (var i = 0; i < 3; i++) {
        final pulse = 0.75 + 0.25 * math.sin(t * math.pi * 4 - i * 0.9);
        canvas.drawCircle(spots[i], radii[i] * pulse,
            Paint()..color = lavender);
        canvas.drawCircle(spots[i], radii[i] * pulse, _outline(1.4));
      }
    }
  }

  @override
  bool shouldRepaint(_SpiderPainter old) => old.t != t || old.mood != mood;
}
