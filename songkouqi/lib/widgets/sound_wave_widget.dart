import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class SoundWaveWidget extends StatefulWidget {
  final double size;
  final Color color;

  const SoundWaveWidget({
    super.key,
    this.size = 140,
    this.color = const Color(0xFFD4C5B5),
  });

  @override
  State<SoundWaveWidget> createState() => _SoundWaveWidgetState();
}

class _SoundWaveWidgetState extends State<SoundWaveWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 4500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: SoundWavePainter(
              animation: _controller,
              color: widget.color,
            ),
          );
        },
      ),
    );
  }
}

class SoundWavePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  SoundWavePainter({
    required this.animation,
    required this.color,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final maxBarHeight = size.height * 0.5;
    final barCount = 25;
    final barSpacing = size.width / (barCount + 1);

    for (int i = 0; i < barCount; i++) {
      final x = barSpacing * (i + 1);
      final distanceFromCenter = (i - barCount / 2).abs();
      final normalizedDistance = distanceFromCenter / (barCount / 2);
      
      final baseHeight = maxBarHeight * (1 - normalizedDistance * 0.8);
      final waveOffset = (animation.value * 2 * math.pi) + (i * 0.4);
      final waveHeight = baseHeight * (0.4 + 0.6 * (1 + math.sin(waveOffset)) / 2);
      
      final barWidth = barSpacing * 0.4;
      final barHeight = waveHeight.clamp(3.0, maxBarHeight);
      
      final opacity = 0.3 + (1 - normalizedDistance) * 0.5;
      
      final paint = Paint()
        ..color = color.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x - barWidth / 2,
            centerY - barHeight / 2,
            barWidth,
            barHeight,
          ),
          Radius.circular(barWidth / 2),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(SoundWavePainter oldDelegate) => true;
}
