import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';

/// نشان شمسه ایرانی برای صفحه آغازین و منوی اصلی
class PersianShamsehLogo extends StatelessWidget {
  const PersianShamsehLogo({super.key, this.size = 112});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ShamsehPainter()),
    );
  }
}

class _ShamsehPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final rOuter = size.width * 0.46;

    // هاله پس‌زمینه فیروزه‌ای
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.turquoise.withValues(alpha: 0.45),
          AppColors.turquoise.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: rOuter));
    canvas.drawCircle(center, rOuter, haloPaint);

    // حلقه طلایی بیرونی
    final goldPen = Paint()
      ..color = AppColors.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;
    canvas.drawCircle(center, rOuter * 0.92, goldPen);

    // ستاره هشت‌پر (دو مربع چرخیده)
    final rStar = size.width * 0.34;
    final starFill = Paint()..color = AppColors.turquoise;
    final thinGold = Paint()
      ..color = AppColors.goldLight
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.014;

    for (final offsetAngle in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final angle = offsetAngle + i * math.pi / 2;
        final x = cx + rStar * math.cos(angle);
        final y = cy + rStar * math.sin(angle);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, starFill);
      canvas.drawPath(path, thinGold);
    }

    // دایره عاجی مرکزی
    final rInner = size.width * 0.21;
    canvas.drawCircle(center, rInner, Paint()..color = AppColors.ivory);
    canvas.drawCircle(center, rInner, thinGold);

    // نشان پیک مرکزی
    final spadePainter = TextPainter(
      text: TextSpan(
        text: '♠',
        style: TextStyle(
          color: AppColors.walnutDark,
          fontSize: size.width * 0.24,
          height: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    spadePainter.paint(
      canvas,
      Offset(cx - spadePainter.width / 2, cy - spadePainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
