import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_typography.dart';

class AnalogClockWidget extends StatelessWidget {
  final DateTime time;
  final double size;

  const AnalogClockWidget({
    super.key,
    required this.time,
    this.size = 260,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _HorologicalChronometerPainter(time),
      ),
    );
  }
}

class _HorologicalChronometerPainter extends CustomPainter {
  final DateTime time;

  _HorologicalChronometerPainter(this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Ambient Horizon Radial Glow
    final horizonGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.solarAmberStart.withOpacity(0.28),
          AppColors.ambientHorizon,
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 1.15));
    canvas.drawCircle(center, radius * 1.15, horizonGlow);

    // 2. Frosted Dial Face Background
    final dialBg = Paint()..color = AppColors.glassSurface;
    canvas.drawCircle(center, radius - 8, dialBg);

    // 3. Specular Border Ring with subtle sweep
    final outerRing = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = const SweepGradient(
        colors: [
          AppColors.specularBorderTop,
          AppColors.specularBorderBottom,
          AppColors.specularBorderTop,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius - 8));
    canvas.drawCircle(center, radius - 8, outerRing);

    // Inner subtle track
    final innerTrack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppColors.specularBorderBottom;
    canvas.drawCircle(center, radius - 30, innerTrack);

    // 4. Horological Tick Marks (60 ticks, progressive amber lighting with seconds)
    final currentSecond = time.second;
    final tickRadius = radius - 14;

    for (int i = 0; i < 60; i++) {
      final angle = (i * 6 - 90) * pi / 180;
      final isMajor = i % 5 == 0;
      final isPastOrCurrent = i <= currentSecond;

      final tickLength = isMajor ? 10.0 : 5.0;
      final strokeWidth = isMajor ? 2.0 : 1.0;

      final outer = Offset(
        center.dx + tickRadius * cos(angle),
        center.dy + tickRadius * sin(angle),
      );
      final inner = Offset(
        center.dx + (tickRadius - tickLength) * cos(angle),
        center.dy + (tickRadius - tickLength) * sin(angle),
      );

      final tickPaint = Paint()
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      if (isPastOrCurrent) {
        tickPaint.color = i == currentSecond
            ? AppColors.solarAmberStart
            : AppColors.solarAmberStart.withOpacity(0.7);
        // Add tiny glow to active second tick
        if (i == currentSecond) {
          final glowDot = Paint()
            ..color = AppColors.solarAmberStart
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
          canvas.drawCircle(outer, 2.5, glowDot);
        }
      } else {
        tickPaint.color = isMajor
            ? AppColors.textSecondary.withOpacity(0.4)
            : AppColors.textSecondary.withOpacity(0.18);
      }

      canvas.drawLine(inner, outer, tickPaint);
    }

    // 5. Digital Display Inside Dial (Tabular figures: HH:mm)
    final hStr = time.hour.toString().padLeft(2, '0');
    final mStr = time.minute.toString().padLeft(2, '0');
    final timeText = '$hStr:$mStr';

    final textSpan = TextSpan(
      text: timeText,
      style: AppTypography.clockDisplay.copyWith(
        color: AppColors.textPrimary,
        fontSize: size.width * 0.19,
        fontWeight: FontWeight.w300,
      ),
    );

    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    final textOffset = Offset(
      center.dx - (textPainter.width / 2),
      center.dy - (textPainter.height / 2) - 8,
    );
    textPainter.paint(canvas, textOffset);

    // 6. Seconds & Atomic Status Pill below digital clock
    final secStr = '.${time.second.toString().padLeft(2, '0')}s';
    final secSpan = TextSpan(
      text: secStr,
      style: AppTypography.clockSeconds.copyWith(
        color: AppColors.solarAmberStart,
        fontSize: size.width * 0.065,
        fontWeight: FontWeight.w600,
      ),
    );
    final secPainter = TextPainter(
      text: secSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    final secOffset = Offset(
      center.dx - (secPainter.width / 2),
      center.dy + (textPainter.height / 2) - 10,
    );
    secPainter.paint(canvas, secOffset);
  }

  @override
  bool shouldRepaint(_HorologicalChronometerPainter oldDelegate) =>
      oldDelegate.time.second != time.second ||
      oldDelegate.time.minute != time.minute ||
      oldDelegate.time.hour != time.hour;
}

