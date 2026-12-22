import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/features/game/domain/models/playing_card.dart';
import 'package:hokm/features/game/domain/models/rank.dart';
import 'package:hokm/features/game/domain/models/suit.dart';

/// سه سبک ظاهری برای پشت کارت‌های بازی (بر پایه طرح اصلی ۰۳)
enum CardBackStyle {
  turquoise,
  burgundy,
  gold,
}

/// مسیر فایل نشان سلطنتی هر خال
String suitAssetPath(Suit suit) {
  switch (suit) {
    case Suit.spades:
      return 'assets/suits/spades.png';
    case Suit.hearts:
      return 'assets/suits/hearts.png';
    case Suit.diamonds:
      return 'assets/suits/diamonds.png';
    case Suit.clubs:
      return 'assets/suits/clubs.png';
  }
}

/// ویجت اختصاصی کارت بازی با پشت کارت اصیل ایرانی و صورت کارت بسیار خوانا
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
    final borderRadius = BorderRadius.circular(width * 0.13);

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
      borderColor = AppColors.gold;
      borderWidth = 1.6;
    } else {
      borderColor = AppColors.walnut.withValues(alpha: 0.50);
      borderWidth = 1.1;
    }

    final shadows = <BoxShadow>[
      BoxShadow(
        color: Colors.black.withValues(alpha: isSelected ? 0.52 : 0.34),
        blurRadius: isSelected ? 14 : 7,
        offset: Offset(0, isSelected ? 8 : 3),
      ),
      if (isHint)
        BoxShadow(
          color: AppColors.gold.withValues(alpha: 0.6),
          blurRadius: 14,
          spreadRadius: 1,
        ),
      if (isWinningHighlight)
        BoxShadow(
          color: AppColors.emeraldWin.withValues(alpha: 0.7),
          blurRadius: 16,
          spreadRadius: 2,
        ),
    ];

    final content = AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: (!faceUp || isPlayable) ? 1.0 : 0.46,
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
    final suitColor = card.suit.isRed ? AppColors.cardRed : AppColors.deepTealDark;
    final isCourt = card.rank.strength >= Rank.jack.strength;
    final rankFontSize = (width * 0.24).clamp(11.0, 21.0);
    final cornerIconSize = (width * 0.20).clamp(10.0, 18.0);
    final centerIconSize = (width * 0.48).clamp(24.0, 44.0);
    final asset = suitAssetPath(card.suit);

    return Container(
      decoration: const BoxDecoration(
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
          // قاب دوتایی طلایی ظریف بدون برخورد با اعداد گوشه
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.all(width * 0.048),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(width * 0.085),
                  border: Border.all(
                    color: (isTrump ? AppColors.gold : AppColors.goldDark)
                        .withValues(alpha: isCourt ? 0.62 : 0.34),
                    width: isCourt ? 1.2 : 0.85,
                  ),
                ),
              ),
            ),
          ),
          // گوشه بالا-چپ (مقدار فارسی و نشان سلطنتی خال)
          Positioned(
            top: height * 0.06,
            left: width * 0.085,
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
                const SizedBox(height: 1),
                Image.asset(
                  asset,
                  width: cornerIconSize,
                  height: cornerIconSize,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          // گوشه پایین-راست (معکوس)
          Positioned(
            bottom: height * 0.06,
            right: width * 0.085,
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
                      color: suitColor.withValues(alpha: 0.88),
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Image.asset(
                    asset,
                    width: cornerIconSize * 0.86,
                    height: cornerIconSize * 0.86,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
          ),
          // نشان سلطنتی مرکزی
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCourt)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Image.asset(
                      'assets/suits/trump.png',
                      width: (width * 0.28).clamp(13.0, 24.0),
                      height: (width * 0.22).clamp(10.0, 19.0),
                      fit: BoxFit.contain,
                    ),
                  ),
                Image.asset(
                  asset,
                  width: centerIconSize,
                  height: centerIconSize,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
          // نشان تاج حکم در گوشه بالا-راست کارت حکم
          if (isTrump)
            Positioned(
              top: height * 0.055,
              right: width * 0.08,
              child: Image.asset(
                'assets/suits/trump.png',
                width: (width * 0.22).clamp(11.0, 18.0),
                height: (width * 0.22).clamp(11.0, 18.0),
                fit: BoxFit.contain,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    final image = Image.asset(
      'assets/cards/card_back_03.png',
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
    );

    if (backStyle == CardBackStyle.turquoise) {
      return image;
    }

    final tint = backStyle == CardBackStyle.burgundy
        ? AppColors.burgundy.withValues(alpha: 0.42)
        : AppColors.gold.withValues(alpha: 0.28);

    return ColorFiltered(
      colorFilter: ColorFilter.mode(tint, BlendMode.srcATop),
      child: image,
    );
  }
}
