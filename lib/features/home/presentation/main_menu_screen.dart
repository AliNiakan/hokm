import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hokm/core/audio/audio_service.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/features/game/presentation/providers/game_providers.dart';
import 'package:hokm/features/game/presentation/screens/game_table_screen.dart';
import 'package:hokm/features/game/presentation/widgets/persian_pattern_background.dart';
import 'package:hokm/features/game/presentation/widgets/persian_shamseh_logo.dart';
import 'package:hokm/features/home/presentation/new_game_screen.dart';
import 'package:hokm/features/home/presentation/tutorial_screen.dart';
import 'package:hokm/features/settings/presentation/settings_screen.dart';
import 'package:hokm/features/statistics/presentation/statistics_screen.dart';

/// منوی اصلی بازی حکم
class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasSavedAsync = ref.watch(hasSavedGameProvider);
    final hasSaved = hasSavedAsync.valueOrNull ?? false;
    final audio = ref.read(audioServiceProvider);

    return Scaffold(
      body: PersianPatternBackground(
        showTableFrame: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const PersianShamsehLogo(size: 102),
                    const SizedBox(height: 14),
                    const Text(
                      AppStrings.appTitle,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 38,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                      ),
                    ),
                    const Text(
                      AppStrings.appSubtitle,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 14,
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.play_arrow_rounded, size: 26),
                        label: const Text(AppStrings.startGame),
                        onPressed: () {
                          audio.play(GameSound.buttonTap);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NewGameScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    if (hasSaved) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.restore_rounded),
                          label: const Text(AppStrings.continueGame),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                AppColors.turquoise.withValues(alpha: 0.28),
                            side: const BorderSide(
                              color: AppColors.turquoiseLight,
                              width: 1.4,
                            ),
                          ),
                          onPressed: () async {
                            audio.play(GameSound.buttonTap);
                            final ok = await ref
                                .read(gameControllerProvider.notifier)
                                .resumeSavedGame();
                            if (!context.mounted) return;
                            if (ok) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const GameTableScreen(),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    _MenuRow(
                      children: [
                        _SecondaryMenuButton(
                          icon: Icons.bar_chart_rounded,
                          label: AppStrings.statistics,
                          onTap: () {
                            audio.play(GameSound.buttonTap);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const StatisticsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        _SecondaryMenuButton(
                          icon: Icons.settings_rounded,
                          label: AppStrings.settings,
                          onTap: () {
                            audio.play(GameSound.buttonTap);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _MenuRow(
                      children: [
                        _SecondaryMenuButton(
                          icon: Icons.menu_book_rounded,
                          label: AppStrings.tutorial,
                          onTap: () {
                            audio.play(GameSound.buttonTap);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TutorialScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        _SecondaryMenuButton(
                          icon: Icons.info_outline_rounded,
                          label: AppStrings.about,
                          onTap: () {
                            audio.play(GameSound.buttonTap);
                            _showAboutDialog(context);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: AppColors.gold),
            SizedBox(width: 8),
            Text(AppStrings.about),
          ],
        ),
        content: const Text(
          AppStrings.aboutDescription,
          style: TextStyle(height: 1.7),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.close),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: children,
    );
  }
}

class _SecondaryMenuButton extends StatelessWidget {
  const _SecondaryMenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppColors.panelSurface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.38),
                width: 1.1,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.goldLight, size: 22),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Vazirmatn',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.ivory,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
