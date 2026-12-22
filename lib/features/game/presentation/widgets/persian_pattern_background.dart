import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';

/// پس‌زمینه میز بازی با بافت هندسی اصیل اصفهان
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
      color: AppColors.deepTealDark,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/backgrounds/table_isfahan_geometry.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
          ),
          // لایه تیره ظریف برای افزایش خوانایی کارت‌ها و متون
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.0,
                colors: [
                  AppColors.deepTealDark.withValues(alpha: showTableFrame ? 0.14 : 0.34),
                  AppColors.deepTealDark.withValues(alpha: showTableFrame ? 0.42 : 0.62),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
