
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

class AnimatedBlueBackground extends StatefulWidget {
  const AnimatedBlueBackground({super.key});

  @override
  State<AnimatedBlueBackground> createState() =>
      _AnimatedBlueBackgroundState();
}

class _AnimatedBlueBackgroundState
    extends State<AnimatedBlueBackground>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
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
        final t = _controller.value * 2 * math.pi;

        final scale = 1.08 + (math.sin(t) * 0.025);

        return Stack(
          fit: StackFit.expand,
          children: [
            // ANIMATED MARBLE IMAGE

            ClipRect(
              child: Transform.translate(
                offset: Offset(
                  math.sin(t) * 12,
                  math.cos(t) * 9,
                ),
                child: Transform.scale(
                  scale: scale,
                  child: Image.asset(
                    'assets/images/login_bg.png',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const ColoredBox(
                        color: Color(0xFF061B3A),
                      );
                    },
                  ),
                ),
              ),
            ),

            // DARK OVERLAY

            Container(
              color: const Color(0xFF020817).withOpacity(0.22),
            ),

            // MOVING BLUE LIGHT WAVES

            CustomPaint(
              painter: _BlueWavePainter(
                progress: _controller.value,
              ),
              size: Size.infinite,
            ),

            // FLOATING LIGHT PARTICLES

            CustomPaint(
              painter: _ParticlePainter(
                progress: _controller.value,
              ),
              size: Size.infinite,
            ),

            // CINEMATIC DARK OVERLAY

            Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.15,
                  colors: [
                    Colors.transparent,
                    const Color(0xFF020817)
                        .withOpacity(0.55),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// BLUE FLOWING LIGHT WAVES

class _BlueWavePainter extends CustomPainter {
  final double progress;

  _BlueWavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    for (int i = 0; i < 5; i++) {
      final path = Path();

      final y = size.height *
          (0.22 + i * 0.15);

      final movement =
          math.sin(t + i * 0.9) * size.height * 0.08;

      path.moveTo(0, y + movement);

      path.cubicTo(
        size.width * 0.25,
        y - 100 + movement,
        size.width * 0.65,
        y + 130 - movement,
        size.width,
        y + math.cos(t + i) * 70,
      );

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 + i * 0.7
        ..color = const Color(0xFF00BFFF)
            .withOpacity(0.09)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          15,
        );

      canvas.drawPath(path, paint);
    }

    // MOVING GLOW LIGHT

    final x = size.width *
        (0.5 + 0.42 * math.sin(t));

    final y = size.height *
        (0.5 + 0.35 * math.cos(t * 0.7));

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF00BFFF).withOpacity(0.28),
          const Color(0xFF087BEA).withOpacity(0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(x, y),
          radius: 180,
        ),
      );

    canvas.drawCircle(
      Offset(x, y),
      180,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BlueWavePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// FLOATING PARTICLES

class _ParticlePainter extends CustomPainter {
  final double progress;

  _ParticlePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(25);

    for (int i = 0; i < 45; i++) {
      final x = random.nextDouble() * size.width;

      final baseY =
          random.nextDouble() * size.height;

      final speed = 0.15 + random.nextDouble() * 0.35;

      final y = (baseY -
          progress * size.height * speed) %
          size.height;

      final radius = 1 + random.nextDouble() * 2;

      final opacity =
          0.15 + 0.45 * (0.5 + 0.5 *
              math.sin(progress * 2 * math.pi + i));

      final paint = Paint()
        ..color = const Color(0xFF75DFFF)
            .withOpacity(opacity);

      canvas.drawCircle(
        Offset(x, y),
        radius,
        paint,
      );

      if (i % 5 == 0) {
        final glowPaint = Paint()
          ..color = const Color(0xFF00BFFF)
              .withOpacity(0.15)
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            7,
          );

        canvas.drawCircle(
          Offset(x, y),
          radius * 3,
          glowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
