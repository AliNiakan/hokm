import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/utilities/persian_numerals.dart';
import 'package:hokm/features/game/domain/models/player.dart';

/// نشانگر بازیکن با آواتار الهام‌گرفته از نگارگری ایرانی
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
    final teamColor = isFriendly ? AppColors.turquoiseLight : AppColors.burgundyLight;
    final avatarSize = compact ? 38.0 : 46.0;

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
              : teamColor.withValues(alpha: 0.55),
          width: isActiveTurn ? 2.0 : 1.1,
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
              SizedBox(
                width: avatarSize,
                height: avatarSize,
                child: CustomPaint(
                  painter: _MiniatureAvatarPainter(
                    index: player.avatarIndex,
                    ringColor: isActiveTurn ? AppColors.gold : teamColor,
                  ),
                ),
              ),
              if (isHakem)
                Positioned(
                  top: -5,
                  right: -5,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.workspace_premium,
                      size: 13,
                      color: AppColors.walnutDark,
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

/// نقاشی برداری ساده و زیبا با الهام از نگارگری و پوشش سنتی ایرانی
class _MiniatureAvatarPainter extends CustomPainter {
  _MiniatureAvatarPainter({required this.index, required this.ringColor});

  final int index;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;

    final bgColors = [
      const Color(0xFF165B58), // شما
      const Color(0xFF6B283A), // تهمینه
      const Color(0xFF1C6E6A), // سهراب (یار)
      const Color(0xFF5A3727), // فریدون
    ];
    final robeColors = [
      AppColors.gold,
      AppColors.burgundyLight,
      AppColors.turquoiseLight,
      AppColors.walnutLight,
    ];
    final headwearColors = [
      AppColors.walnutDark,
      AppColors.ivoryDark,
      AppColors.ivory,
      AppColors.goldDark,
    ];

    final i = index % 4;
    canvas.drawCircle(c, r, Paint()..color = bgColors[i]);

    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: c, radius: r - 1.5)),
    );

    // شانه و قبا
    final robe = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(c.dx, size.height * 0.56, size.width, size.height)
      ..close();
    canvas.drawPath(robe, Paint()..color = robeColors[i]);

    // صورت
    canvas.drawCircle(
      Offset(c.dx, size.height * 0.45),
      r * 0.34,
      Paint()..color = const Color(0xFFEBC8A6),
    );

    // کلاه/دستار سنتی ایرانی
    final hat = Rect.fromCenter(
      center: Offset(c.dx, size.height * 0.28),
      width: r * 0.85,
      height: r * 0.42,
    );
    canvas.drawOval(hat, Paint()..color = headwearColors[i]);

    canvas.restore();

    // حلقه طلایی/تیمی بیرونی
    canvas.drawCircle(
      c,
      r - 1,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniatureAvatarPainter oldDelegate) =>
      oldDelegate.index != index || oldDelegate.ringColor != ringColor;
}
