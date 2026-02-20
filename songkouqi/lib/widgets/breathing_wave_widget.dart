import 'package:flutter/material.dart';
import 'dart:math' as math;

class BreathingWaveWidget extends StatefulWidget {
  final double size;
  final Color color;
  final Duration duration;

  const BreathingWaveWidget({
    super.key,
    this.size = 100,
    this.color = const Color(0xFFD4B896),
    this.duration = const Duration(seconds: 3),
  });

  @override
  State<BreathingWaveWidget> createState() => _BreathingWaveWidgetState();
}

class _BreathingWaveWidgetState extends State<BreathingWaveWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: BreathingWavePainter(
            progress: _animation.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class BreathingWavePainter extends CustomPainter {
  final double progress;
  final Color color;

  BreathingWavePainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final maxWidth = size.width * 0.95;
    final maxHeight = size.height * 0.5;

    final paint = Paint()
      ..color = color.withOpacity(0.3 + progress * 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 + progress * 1;

    const barCount = 35;
    final barSpacing = maxWidth / (barCount - 1);

    for (int i = 0; i < barCount; i++) {
      final x = centerX - maxWidth / 2 + i * barSpacing;
      final distanceFromCenter = (i - barCount / 2).abs();
      final normalizedDistance = distanceFromCenter / (barCount / 2);
      
      final baseHeight = maxHeight * (1 - normalizedDistance * 0.7);
      final waveOffset = math.sin((i / barCount * 4 + progress * 2) * math.pi) * 0.3;
      final barHeight = baseHeight * (0.5 + progress * 0.5 + waveOffset * 0.3);
      
      final barX = x;
      final barTop = centerY - barHeight / 2;
      final barBottom = centerY + barHeight / 2;
      
      final alpha = (1 - normalizedDistance * 0.6).clamp(0.0, 1.0);
      paint.color = color.withOpacity(alpha * (0.2 + progress * 0.5));
      
      final path = Path();
      path.moveTo(barX, barTop);
      path.lineTo(barX, barBottom);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BreathingWavePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
