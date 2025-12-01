import 'dart:math';
import 'package:flutter/material.dart';
import 'package:health_coach/core/theme/app_colors.dart';

class VitalityOrb extends StatefulWidget {
  final double healthProgress; // 0.0 to 1.0
  final double energyProgress; // 0.0 to 1.0
  final double balanceProgress; // 0.0 to 1.0

  const VitalityOrb({
    Key? key,
    required this.healthProgress,
    required this.energyProgress,
    required this.balanceProgress,
  }) : super(key: key);

  @override
  State<VitalityOrb> createState() => _VitalityOrbState();
}

class _VitalityOrbState extends State<VitalityOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(300, 300),
          painter: _OrbPainter(
            animationValue: _controller.value,
            health: widget.healthProgress,
            energy: widget.energyProgress,
            balance: widget.balanceProgress,
          ),
        );
      },
    );
  }
}

class _OrbPainter extends CustomPainter {
  final double animationValue;
  final double health;
  final double energy;
  final double balance;

  _OrbPainter({
    required this.animationValue,
    required this.health,
    required this.energy,
    required this.balance,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // Base Glow
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [AppColors.neonPurple.withOpacity(0.2), Colors.transparent],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius));
    canvas.drawCircle(center, maxRadius, glowPaint);

    // Layer 1: Health (Base Structure) - Rotating Triangle/Circle Hybrid
    _drawLayer(
      canvas,
      center,
      maxRadius * 0.8,
      health,
      AppColors.cyanLuminescence,
      3, // Triangle-ish
      animationValue * 2 * pi,
    );

    // Layer 2: Energy (Activity) - Rotating Square/Circle Hybrid
    _drawLayer(
      canvas,
      center,
      maxRadius * 0.6,
      energy,
      AppColors.electricLime,
      4, // Square-ish
      -animationValue * 2 * pi * 1.5,
    );

    // Layer 3: Balance (Mindfulness) - Inner Core
    _drawLayer(
      canvas,
      center,
      maxRadius * 0.3,
      balance,
      AppColors.hotPinkEnergy,
      8, // Octagon-ish
      animationValue * 2 * pi * 0.5,
    );
  }

  void _drawLayer(
    Canvas canvas,
    Offset center,
    double radius,
    double progress,
    Color color,
    int sides,
    double rotation,
  ) {
    final paint = Paint()
      ..color = color.withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth =
          2.0 +
          (progress * 4.0) // Thicker line for more progress
      ..strokeCap = StrokeCap.round;

    // Add glow to the stroke
    paint.maskFilter = const MaskFilter.blur(BlurStyle.solid, 8);

    final path = Path();
    final angleStep = (2 * pi) / sides;

    for (int i = 0; i < sides; i++) {
      // Morphing factor: 0.0 = Polygon, 1.0 = Circle
      // We use progress to determine how "complete" or "circular" it looks
      // But for "Artistic", let's make it breathe.

      final breathingRadius = radius + (sin(rotation + i) * 10 * progress);

      final angle = (i * angleStep) + rotation;
      final x = center.dx + breathingRadius * cos(angle);
      final y = center.dy + breathingRadius * sin(angle);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        // Use quadratic bezier for organic feel
        final prevAngle = ((i - 1) * angleStep) + rotation;
        final controlRadius = breathingRadius * 1.2; // Bulge out
        final controlX =
            center.dx + controlRadius * cos((angle + prevAngle) / 2);
        final controlY =
            center.dy + controlRadius * sin((angle + prevAngle) / 2);

        path.quadraticBezierTo(controlX, controlY, x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);

    // Draw connection lines to center for "Network" feel if high progress
    if (progress > 0.8) {
      final linePaint = Paint()
        ..color = color.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      for (int i = 0; i < sides; i++) {
        final angle = (i * angleStep) + rotation;
        final x = center.dx + radius * cos(angle);
        final y = center.dy + radius * sin(angle);
        canvas.drawLine(center, Offset(x, y), linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) => true;
}
