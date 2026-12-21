import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/core/utilities/persian_numerals.dart';
import 'package:hokm/features/game/presentation/providers/game_providers.dart';
import 'package:hokm/features/game/presentation/widgets/persian_pattern_background.dart';

/// صفحه آمار و سوابق بازی‌ها
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepTealDark,
        title: const Text(AppStrings.statistics),
        centerTitle: true,
        actions: [
          if (stats.gamesPlayed > 0)
            IconButton(
              tooltip: AppStrings.resetStats,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text(AppStrings.resetStats),
                    content: const Text('آیا از پاک کردن تمام آمار مطمئن هستید؟'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(ctx).pop(false),
                        child: const Text(AppStrings.cancel),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.of(ctx).pop(true),
                        child: const Text(AppStrings.confirm),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await ref.read(statsProvider.notifier).reset();
                }
              },
            ),
        ],
      ),
      body: PersianPatternBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _StatTile(
                        label: AppStrings.gamesPlayed,
                        value: PersianNumerals.fromInt(stats.gamesPlayed),
                        icon: Icons.sports_esports_rounded,
                      ),
                      _StatTile(
                        label: AppStrings.winRate,
                        value:
                            '${PersianNumerals.fromInt(stats.winRate.round())}٪',
                        icon: Icons.trending_up_rounded,
                      ),
                      _StatTile(
                        label: AppStrings.gamesWon,
                        value: PersianNumerals.fromInt(stats.gamesWon),
                        icon: Icons.emoji_events_rounded,
                        accent: AppColors.emeraldWin,
                      ),
                      _StatTile(
                        label: AppStrings.gamesLost,
                        value: PersianNumerals.fromInt(stats.gamesLost),
                        icon: Icons.shield_outlined,
                        accent: AppColors.burgundyLight,
                      ),
                      _StatTile(
                        label: AppStrings.roundsWon,
                        value: PersianNumerals.fromInt(stats.roundsWon),
                        icon: Icons.style_rounded,
                      ),
                      _StatTile(
                        label: AppStrings.kotsScored,
                        value: PersianNumerals.fromInt(stats.kotsScored),
                        icon: Icons.local_fire_department_rounded,
                        accent: AppColors.goldLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    AppStrings.matchHistory,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.goldLight,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (stats.history.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.panelSurface.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.panelBorder,
                        ),
                      ),
                      child: const Text(
                        AppStrings.noHistory,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedText),
                      ),
                    )
                  else
                    for (final entry in stats.history)
                      Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.panelSurface.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: (entry.won
                                    ? AppColors.emeraldWin
                                    : AppColors.burgundyLight)
                                .withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              entry.won
                                  ? Icons.check_circle_rounded
                                  : Icons.cancel_rounded,
                              color: entry.won
                                  ? AppColors.emeraldWin
                                  : AppColors.burgundyLight,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${entry.won ? AppStrings.win : AppStrings.loss} • سطح ${entry.difficulty.persianName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ivory,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${PersianNumerals.fromInt(entry.teamAScore)} - ${PersianNumerals.fromInt(entry.teamBScore)}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.goldLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.accent = AppColors.goldLight,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.panelSurface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: accent, size: 22),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.ivory,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.mutedText,
            ),
          ),
        ],
      ),
    );
  }
}
