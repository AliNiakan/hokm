import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/rank.dart';

/// سه سبک ظاهری برای پشت کارت‌های بازی
enum CardBackStyle {
  turquoise,
  burgundy,
  gold,
}

/// ویجت اختصاصی کارت بازی با طراحی لوکس ایرانی و خوانایی بسیار بالا
class CardWidget extends StatelessWidget {
  const CardWidget({
    super.key,
    required this.card,
    this.width = 68,
    this.height = 98,
    this.faceUp = true,
    this.isSelected = false,
    this.isPlayable = true,
    this.isHint = false,
    this.isTrump = false,
    this.isWinningHighlight = false,
    this.backStyle = CardBackStyle.turquoise,
    this.onTap,
  });

  final PlayingCard card;
  final double width;
  final double height;
  final bool faceUp;
  final bool isSelected;
  final bool isPlayable;
  final bool isHint;
  final bool isTrump;
  final bool isWinningHighlight;
  final CardBackStyle backStyle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(width * 0.14);

    final Color borderColor;
    final double borderWidth;
    if (isWinningHighlight) {
      borderColor = AppColors.emeraldWin;
      borderWidth = 2.6;
    } else if (isHint) {
      borderColor = AppColors.goldLight;
      borderWidth = 2.6;
    } else if (isSelected) {
      borderColor = AppColors.gold;
      borderWidth = 2.3;
    } else if (isTrump && faceUp) {
      borderColor = AppColors.gold.withValues(alpha: 0.72);
      borderWidth = 1.6;
    } else {
      borderColor = AppColors.walnut.withValues(alpha: 0.45);
      borderWidth = 1.1;
    }

    final shadows = <BoxShadow>[
      BoxShadow(
        color: Colors.black.withValues(alpha: isSelected ? 0.5 : 0.3),
        blurRadius: isSelected ? 14 : 6,
        offset: Offset(0, isSelected ? 8 : 3),
      ),
      if (isHint)
        BoxShadow(
          color: AppColors.gold.withValues(alpha: 0.55),
          blurRadius: 14,
          spreadRadius: 1,
        ),
      if (isWinningHighlight)
        BoxShadow(
          color: AppColors.emeraldWin.withValues(alpha: 0.65),
          blurRadius: 16,
          spreadRadius: 2,
        ),
    ];

    final content = AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: (!faceUp || isPlayable) ? 1.0 : 0.48,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: shadows,
          color: faceUp ? AppColors.ivoryLight : AppColors.deepTeal,
        ),
        clipBehavior: Clip.antiAlias,
        child: faceUp ? _buildFace() : _buildBack(),
      ),
    );

    if (onTap == null) return content;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: content,
    );
  }

  Widget _buildFace() {
    final suitColor = card.suit.isRed ? AppColors.cardRed : AppColors.cardBlack;
    final isCourt = card.rank.strength >= Rank.jack.strength;
    final rankFontSize = (width * 0.25).clamp(11.0, 22.0);
    final cornerSuitSize = (width * 0.19).clamp(9.0, 16.0);
    final centerSuitSize = (width * 0.42).clamp(18.0, 38.0);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.ivoryLight,
            AppColors.ivory,
          ],
        ),
      ),
      child: Stack(
        children: [
          // قاب تزئینی داخلی ظریف
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(width * 0.055),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(width * 0.09),
                  border: Border.all(
                    color: (isTrump ? AppColors.gold : AppColors.walnut)
                        .withValues(alpha: isCourt ? 0.45 : 0.20),
                    width: isCourt ? 1.1 : 0.7,
                  ),
                ),
              ),
            ),
          ),
          // گوشه بالا-چپ (مقدار و خال)
          Positioned(
            top: height * 0.055,
            left: width * 0.09,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  card.rank.persianLabel,
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: rankFontSize,
                    fontWeight: FontWeight.w700,
                    color: suitColor,
                    height: 1.0,
                  ),
                ),
                Text(
                  card.suit.symbol,
                  style: TextStyle(
                    fontSize: cornerSuitSize,
                    color: suitColor,
                    height: 1.05,
                  ),
                ),
              ],
            ),
          ),
          // گوشه پایین-راست (معکوس)
          Positioned(
            bottom: height * 0.055,
            right: width * 0.09,
            child: Transform.rotate(
              angle: math.pi,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    card.rank.persianLabel,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      fontSize: rankFontSize * 0.85,
                      fontWeight: FontWeight.w700,
                      color: suitColor.withValues(alpha: 0.85),
                      height: 1.0,
                    ),
                  ),
                  Text(
                    card.suit.symbol,
                    style: TextStyle(
                      fontSize: cornerSuitSize * 0.85,
                      color: suitColor.withValues(alpha: 0.85),
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // نماد مرکزی خوانا
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCourt)
                  Icon(
                    Icons.auto_awesome,
                    size: width * 0.14,
                    color: AppColors.goldDark.withValues(alpha: 0.75),
                  ),
                Text(
                  card.suit.symbol,
                  style: TextStyle(
                    fontSize: centerSuitSize,
                    color: suitColor,
                    height: 1.0,
                  ),
                ),
              ],
            ),
          ),
          // نشان کوچک طلایی برای کارت حکم
          if (isTrump)
            Positioned(
              top: height * 0.06,
              right: width * 0.09,
              child: Container(
                width: (width * 0.13).clamp(6.0, 10.0),
                height: (width * 0.13).clamp(6.0, 10.0),
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    return CustomPaint(
      painter: _CardBackPainter(style: backStyle),
    );
  }
}

class _CardBackPainter extends CustomPainter {
  _CardBackPainter({required this.style});

  final CardBackStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Color baseColor;
    final Color accentColor;
    switch (style) {
      case CardBackStyle.turquoise:
        baseColor = AppColors.deepTeal;
        accentColor = AppColors.turquoise;
      case CardBackStyle.burgundy:
        baseColor = AppColors.burgundyDark;
        accentColor = AppColors.burgundy;
      case CardBackStyle.gold:
        baseColor = AppColors.walnutDark;
        accentColor = AppColors.walnutLight;
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = baseColor,
    );

    final inset = size.width * 0.1;
    final innerRect = Rect.fromLTWH(
      inset,
      inset,
      size.width - inset * 2,
      size.height - inset * 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, Radius.circular(size.width * 0.06)),
      Paint()..color = accentColor,
    );

    final goldPen = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, Radius.circular(size.width * 0.06)),
      goldPen,
    );

    // لوزی مرکزی ایرانی
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = innerRect.width * 0.38;
    final ry = innerRect.height * 0.28;
    final diamond = Path()
      ..moveTo(cx, cy - ry)
      ..lineTo(cx + rx, cy)
      ..lineTo(cx, cy + ry)
      ..lineTo(cx - rx, cy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = baseColor);
    canvas.drawPath(diamond, goldPen);

    canvas.drawCircle(
      Offset(cx, cy),
      size.width * 0.08,
      Paint()..color = AppColors.gold,
    );
  }

  @override
  bool shouldRepaint(covariant _CardBackPainter oldDelegate) =>
      oldDelegate.style != style;
}
