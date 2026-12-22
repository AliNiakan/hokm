import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/utilities/persian_numerals.dart';
import 'package:hokm/features/game/domain/models/player.dart';

/// مسیر فایل آواتار نگارگری ایرانی هر بازیکن
String avatarAssetForIndex(int index) {
  switch (index % 4) {
    case 0:
      return 'assets/avatars/avatar_south.png';
    case 1:
      return 'assets/avatars/avatar_east.png';
    case 2:
      return 'assets/avatars/avatar_north.png';
    default:
      return 'assets/avatars/avatar_west.png';
  }
}

/// نشانگر بازیکن با آواتار نگارگری ایرانی درون قاب دایره‌ای
class PersianAvatarWidget extends StatelessWidget {
  const PersianAvatarWidget({
    super.key,
    required this.player,
    required this.isActiveTurn,
    required this.isHakem,
    this.compact = false,
  });

  final Player player;
  final bool isActiveTurn;
  final bool isHakem;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isFriendly = player.team == Team.teamA;
    final teamColor =
        isFriendly ? AppColors.turquoiseLight : AppColors.burgundyLight;
    final avatarSize = compact ? 42.0 : 50.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 5 : 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.panelSurface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActiveTurn
              ? AppColors.goldLight
              : teamColor.withValues(alpha: 0.65),
          width: isActiveTurn ? 2.0 : 1.2,
        ),
        boxShadow: isActiveTurn
            ? [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: 0.45),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : const [],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: avatarSize,
                height: avatarSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.ivory.withValues(alpha: 0.12),
                  border: Border.all(
                    color: isActiveTurn ? AppColors.goldLight : teamColor,
                    width: 2.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  avatarAssetForIndex(player.avatarIndex),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              if (isHakem)
                Positioned(
                  top: -6,
                  right: -6,
                  child: Container(
                    width: 20,
                    height: 20,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.deepTealDark,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.goldLight, width: 1.2),
                    ),
                    child: Image.asset(
                      'assets/suits/trump.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                player.name,
                style: TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: compact ? 11.5 : 12.5,
                  fontWeight: FontWeight.w700,
                  color: isActiveTurn ? AppColors.goldLight : AppColors.ivory,
                ),
              ),
              if (!player.isHuman)
                Text(
                  '${PersianNumerals.fromInt(player.hand.length)} برگ',
                  style: TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: compact ? 10 : 10.5,
                    color: AppColors.mutedText,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
