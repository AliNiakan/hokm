import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';

/// پس‌زمینه میز بازی با نقش هندسی ظریف ایرانی (گره‌چینی)
class PersianPatternBackground extends StatelessWidget {
  const PersianPatternBackground({
    super.key,
    required this.child,
    this.showTableFrame = false,
  });

  final Widget child;
  final bool showTableFrame;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.05,
          colors: [
            AppColors.deepTealLight,
            AppColors.deepTeal,
            AppColors.deepTealDark,
          ],
          stops: [0.0, 0.58, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _GirihPatternPainter(showMedallion: showTableFrame),
          ),
          if (showTableFrame)
            IgnorePointer(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _GirihPatternPainter extends CustomPainter {
  _GirihPatternPainter({required this.showMedallion});

  final bool showMedallion;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    const tile = 78.0;
    final cols = (size.width / tile).ceil() + 1;
    final rows = (size.height / tile).ceil() + 1;

    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final cx = c * tile;
        final cy = r * tile;
        final path = Path();
        const radius = tile * 0.32;
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          final rad = i.isEven ? radius : radius * 0.58;
          final x = cx + rad * math.cos(angle);
          final y = cy + rad * math.sin(angle);
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        canvas.drawPath(path, linePaint);
      }
    }

    if (showMedallion) {
      final center = Offset(size.width / 2, size.height / 2);
      final minSide = math.min(size.width, size.height);
      final medRadius = minSide * 0.23;

      final medFill = Paint()
        ..color = AppColors.turquoise.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill;
      final medStroke = Paint()
        ..color = AppColors.gold.withValues(alpha: 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4;

      canvas.drawCircle(center, medRadius, medFill);
      canvas.drawCircle(center, medRadius, medStroke);
      canvas.drawCircle(center, medRadius * 0.84, medStroke);

      // شمسه ۸پر ظریف در مرکز میز
      final star = Path();
      for (var i = 0; i < 16; i++) {
        final angle = i * math.pi / 8;
        final rad = i.isEven ? medRadius * 0.78 : medRadius * 0.56;
        final x = center.dx + rad * math.cos(angle);
        final y = center.dy + rad * math.sin(angle);
        if (i == 0) {
          star.moveTo(x, y);
        } else {
          star.lineTo(x, y);
        }
      }
      star.close();
      canvas.drawPath(star, medStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _GirihPatternPainter oldDelegate) =>
      oldDelegate.showMedallion != showMedallion;
}
