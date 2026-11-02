import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';

class AnalogClockWidget extends StatelessWidget {
  final DateTime time;
  final double size;

  const AnalogClockWidget({super.key, required this.time, this.size = 220});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AnalogClockPainter(time),
      ),
    );
  }
}

class _AnalogClockPainter extends CustomPainter {
  final DateTime time;
  _AnalogClockPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Outer glow ring
    final glowPaint = Paint()
      ..color = AppColors.glowAmberSoft
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(center, radius - 4, glowPaint);

    // Clock face background
    final bgPaint = Paint()..color = AppColors.surfaceDark;
    canvas.drawCircle(center, radius - 4, bgPaint);

    // Outer ring
    final ringPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, radius - 4, ringPaint);

    // Hour markers
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30 - 90) * pi / 180;
      final isQuarter = i % 3 == 0;
      final markerLen = isQuarter ? 14.0 : 8.0;
      final markerWidth = isQuarter ? 2.5 : 1.5;

      final outer = Offset(
        center.dx + (radius - 12) * cos(angle),
        center.dy + (radius - 12) * sin(angle),
      );
      final inner = Offset(
        center.dx + (radius - 12 - markerLen) * cos(angle),
        center.dy + (radius - 12 - markerLen) * sin(angle),
      );

      final markerPaint = Paint()
        ..color = isQuarter ? AppColors.primary : AppColors.border
        ..strokeWidth = markerWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawLine(inner, outer, markerPaint);
    }

    // Hour hand
    final hourAngle = ((time.hour % 12 + time.minute / 60) * 30 - 90) * pi / 180;
    _drawHand(canvas, center, radius * 0.5, hourAngle, AppColors.textPrimary, 4.0);

    // Minute hand
    final minuteAngle = ((time.minute + time.second / 60) * 6 - 90) * pi / 180;
    _drawHand(canvas, center, radius * 0.7, minuteAngle, AppColors.textPrimary, 3.0);

    // Second hand
    final secondAngle = (time.second * 6 - 90) * pi / 180;
    _drawHand(canvas, center, radius * 0.75, secondAngle, AppColors.primary, 1.5);

    // Center dot
    final centerDotGlow = Paint()
      ..color = AppColors.glowAmber
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(center, 8, centerDotGlow);

    final centerDotPaint = Paint()..color = AppColors.primary;
    canvas.drawCircle(center, 5, centerDotPaint);

    final innerDot = Paint()..color = AppColors.backgroundDark;
    canvas.drawCircle(center, 2, innerDot);
  }

  void _drawHand(Canvas canvas, Offset center, double length, double angle,
      Color color, double width) {
    final end = Offset(
      center.dx + length * cos(angle),
      center.dy + length * sin(angle),
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, end, paint);
  }

  @override
  bool shouldRepaint(_AnalogClockPainter oldDelegate) =>
      oldDelegate.time != time;
}
