import 'package:flutter/material.dart';
import 'package:game_bottle_flip/ds/app_colors.dart';

/// Continuous oscillating power bar drawn via [CustomPainter].
///
/// The bar runs left-to-right; the green band is the success window and
/// the cream needle is the player's current pick. Tap is read by the
/// gameplay screen separately — this widget is purely visual.
class PowerMeter extends StatelessWidget {
  const PowerMeter({
    required this.position,
    required this.targetCenter,
    required this.targetHalfWidth,
    super.key,
    this.height = 28,
  });

  final double position;
  final double targetCenter;
  final double targetHalfWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height + 18,
      child: CustomPaint(
        painter: _MeterPainter(
          position: position,
          targetCenter: targetCenter,
          targetHalfWidth: targetHalfWidth,
          barHeight: height,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.position,
    required this.targetCenter,
    required this.targetHalfWidth,
    required this.barHeight,
  });

  final double position;
  final double targetCenter;
  final double targetHalfWidth;
  final double barHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final yTop = (size.height - barHeight) / 2;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, yTop, w, barHeight),
      const Radius.circular(14),
    );
    canvas.drawRRect(
      barRect,
      Paint()..color = AppColors.background,
    );
    final targetRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        (targetCenter - targetHalfWidth) * w,
        yTop + 3,
        targetHalfWidth * 2 * w,
        barHeight - 6,
      ),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      targetRect,
      Paint()..color = AppColors.primary,
    );
    canvas.drawRRect(
      targetRect,
      Paint()
        ..color = AppColors.text
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawRRect(
      barRect,
      Paint()
        ..color = AppColors.secondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final needleX = position * w;
    final needlePaint = Paint()..color = AppColors.text;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(needleX, yTop + barHeight / 2),
          width: 6,
          height: barHeight + 12,
        ),
        const Radius.circular(3),
      ),
      needlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MeterPainter old) =>
      old.position != position ||
      old.targetCenter != targetCenter ||
      old.targetHalfWidth != targetHalfWidth;
}
