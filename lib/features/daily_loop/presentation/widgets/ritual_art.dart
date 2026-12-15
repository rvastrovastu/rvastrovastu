import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A japa mala: a ring of rudraksha beads with the larger guru bead and a
/// saffron tassel at the bottom. Once today's japa is done the beads catch
/// a warm golden light.
class JapaMala extends StatelessWidget {
  final bool done;
  final double size;

  const JapaMala({super.key, required this.done, required this.size});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: done ? 1 : 0),
    duration: const Duration(milliseconds: 500),
    builder: (context, glow, _) =>
        CustomPaint(size: Size.square(size), painter: _MalaPainter(glow)),
  );
}

class _MalaPainter extends CustomPainter {
  final double glow;

  _MalaPainter(this.glow);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.42);
    final ring = w * 0.3;

    if (glow > 0) {
      canvas.drawCircle(
        center,
        ring * 1.45,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFC94D).withValues(alpha: 0.45 * glow),
              const Color(0xFFFFC94D).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: ring * 1.45)),
      );
    }

    // The thread.
    canvas.drawCircle(
      center,
      ring,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.015
        ..color = const Color(0xFFE8B04A).withValues(alpha: 0.7),
    );

    // Tassel under the guru bead.
    final guru = Offset(center.dx, center.dy + ring);
    final tasselTop = guru.translate(0, w * 0.07);
    final tassel = Path()
      ..moveTo(tasselTop.dx - w * 0.035, tasselTop.dy)
      ..lineTo(tasselTop.dx + w * 0.035, tasselTop.dy)
      ..lineTo(tasselTop.dx + w * 0.085, h * 0.97)
      ..lineTo(tasselTop.dx - w * 0.085, h * 0.97)
      ..close();
    canvas.drawPath(
      tassel,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFF8A1E), Color(0xFFE0461A)],
        ).createShader(Rect.fromLTRB(0, tasselTop.dy, w, h)),
    );
    final strand = Paint()
      ..strokeWidth = w * 0.008
      ..color = const Color(0xFFFFC27A).withValues(alpha: 0.7);
    for (var i = -2; i <= 2; i++) {
      canvas.drawLine(
        tasselTop.translate(i * w * 0.012, w * 0.02),
        Offset(tasselTop.dx + i * w * 0.03, h * 0.95),
        strand,
      );
    }
    // The knot.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: tasselTop, width: w * 0.1, height: w * 0.05),
        Radius.circular(w * 0.02),
      ),
      Paint()..color = const Color(0xFFB8321A),
    );

    // Beads, leaving a gap at the bottom for the guru bead.
    const count = 18;
    final bead = w * 0.064;
    for (var i = 0; i < count; i++) {
      final a = math.pi / 2 + (i + 1) * 2 * math.pi / (count + 1);
      _bead(
        canvas,
        Offset(center.dx + ring * math.cos(a), center.dy + ring * math.sin(a)),
        bead,
      );
    }
    _bead(canvas, guru, bead * 1.45);
  }

  void _bead(Canvas canvas, Offset at, double r) {
    final base = Color.lerp(
      const Color(0xFF8A4A22),
      const Color(0xFFD9962E),
      glow,
    )!;
    final dark = Color.lerp(
      const Color(0xFF4A220E),
      const Color(0xFF8A5A12),
      glow,
    )!;
    canvas.drawCircle(
      at,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          colors: [Color.lerp(base, Colors.white, 0.35)!, base, dark],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
    // Rudraksha grooves.
    final groove = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.14
      ..color = dark.withValues(alpha: 0.55);
    canvas.drawArc(
      Rect.fromCircle(center: at, radius: r * 0.55),
      -1.2,
      2.4,
      false,
      groove,
    );
  }

  @override
  bool shouldRepaint(_MalaPainter old) => old.glow != glow;
}

/// A copper kalash with mango leaves and a coconut, for today's remedy.
/// Once it is done a soft golden halo rises behind it.
class RemedyKalash extends StatelessWidget {
  final bool done;
  final double size;

  const RemedyKalash({super.key, required this.done, required this.size});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: done ? 1 : 0),
    duration: const Duration(milliseconds: 500),
    builder: (context, glow, _) =>
        CustomPaint(size: Size.square(size), painter: _KalashPainter(glow)),
  );
}

class _KalashPainter extends CustomPainter {
  final double glow;

  _KalashPainter(this.glow);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    if (glow > 0) {
      final c = Offset(cx, h * 0.45);
      canvas.drawCircle(
        c,
        w * 0.5,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFC94D).withValues(alpha: 0.5 * glow),
              const Color(0xFFFFC94D).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: w * 0.5)),
      );
    }

    // Mango leaves fanning out of the mouth.
    final mouth = Offset(cx, h * 0.36);
    for (final angle in [-2.35, -1.95, -1.57, -1.19, -0.79]) {
      _leaf(canvas, mouth, angle, w * 0.27, w * 0.085);
    }

    // Coconut.
    final coconut = Rect.fromCenter(
      center: Offset(cx, h * 0.24),
      width: w * 0.27,
      height: h * 0.23,
    );
    canvas.drawOval(
      coconut,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFC08A55), Color(0xFF8A5A2E), Color(0xFF5A3518)],
          stops: [0, 0.55, 1],
        ).createShader(coconut),
    );
    // Its tuft.
    final tuft = Paint()
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFA8743E);
    final top = Offset(cx, coconut.top + h * 0.01);
    canvas.drawLine(top, top.translate(-w * 0.03, -h * 0.06), tuft);
    canvas.drawLine(top, top.translate(w * 0.025, -h * 0.065), tuft);

    // Pot body.
    final body = Rect.fromCircle(
      center: Offset(cx, h * 0.66),
      radius: w * 0.26,
    );
    final copper = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.35, -0.35),
        colors: [Color(0xFFF2B07A), Color(0xFFD07438), Color(0xFF8A3A16)],
        stops: [0, 0.5, 1],
      ).createShader(body);
    // Neck.
    final neck = Rect.fromCenter(
      center: Offset(cx, h * 0.42),
      width: w * 0.24,
      height: h * 0.1,
    );
    canvas.drawRect(neck, copper);
    canvas.drawOval(body, copper);
    // Rim.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.375),
          width: w * 0.36,
          height: h * 0.055,
        ),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = const Color(0xFFE8B04A),
    );
    // Red thread (mauli) around the neck.
    canvas.drawLine(
      Offset(neck.left, h * 0.445),
      Offset(neck.right, h * 0.445),
      Paint()
        ..strokeWidth = h * 0.022
        ..color = const Color(0xFFD62828),
    );
    // Kumkum dots on the body.
    final kumkum = Paint()..color = const Color(0xFFD62828);
    canvas.drawCircle(Offset(cx, h * 0.64), w * 0.03, kumkum);
    canvas.drawCircle(Offset(cx - w * 0.08, h * 0.66), w * 0.018, kumkum);
    canvas.drawCircle(Offset(cx + w * 0.08, h * 0.66), w * 0.018, kumkum);
    // Shine.
    canvas.drawArc(
      body.deflate(w * 0.05),
      3.6,
      0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.025
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    // Base.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.92),
        width: w * 0.3,
        height: h * 0.05,
      ),
      Paint()..color = const Color(0xFF8A3A16),
    );
  }

  void _leaf(Canvas canvas, Offset from, double angle, double len, double wid) {
    canvas.save();
    canvas.translate(from.dx, from.dy);
    canvas.rotate(angle);
    final leaf = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -wid, len, 0)
      ..quadraticBezierTo(len * 0.5, wid, 0, 0)
      ..close();
    canvas.drawPath(
      leaf,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF2E7D32), Color(0xFF66BB6A)],
        ).createShader(Rect.fromLTWH(0, -wid, len, wid * 2)),
    );
    canvas.drawLine(
      Offset.zero,
      Offset(len * 0.9, 0),
      Paint()
        ..strokeWidth = wid * 0.12
        ..color = const Color(0xFF1B5E20).withValues(alpha: 0.7),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_KalashPainter old) => old.glow != glow;
}
