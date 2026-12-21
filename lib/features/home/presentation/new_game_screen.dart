import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hokm/core/audio/audio_service.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/features/game/domain/models/player.dart';
import 'package:hokm/features/game/presentation/providers/game_providers.dart';
import 'package:hokm/features/game/presentation/screens/game_table_screen.dart';
import 'package:hokm/features/game/presentation/widgets/persian_pattern_background.dart';

/// صفحه انتخاب سطح هوش مصنوعی و شروع بازی جدید
class NewGameScreen extends ConsumerStatefulWidget {
  const NewGameScreen({super.key});

  @override
  ConsumerState<NewGameScreen> createState() => _NewGameScreenState();
}

class _NewGameScreenState extends ConsumerState<NewGameScreen> {
  AiDifficulty _selected = AiDifficulty.normal;

  @override
  void initState() {
    super.initState();
    _loadLastDifficulty();
  }

  Future<void> _loadLastDifficulty() async {
    final last = await ref.read(storageServiceProvider).loadLastDifficulty();
    if (mounted) {
      setState(() => _selected = last);
    }
  }

  @override
  Widget build(BuildContext context) {
    final audio = ref.read(audioServiceProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepTealDark,
        title: const Text(AppStrings.newGame),
        centerTitle: true,
      ),
      body: PersianPatternBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      AppStrings.selectDifficulty,
                      style: TextStyle(
                        fontFamily: 'Vazirmatn',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final diff in AiDifficulty.values) ...[
                      _DifficultyCard(
                        difficulty: diff,
                        selected: _selected == diff,
                        onTap: () {
                          audio.play(GameSound.buttonTap);
                          setState(() => _selected = diff);
                        },
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.panelSurface.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.turquoise.withValues(alpha: 0.4),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.verified_user_rounded,
                            color: AppColors.turquoiseLight,
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'پخش برگ‌ها در تمام سطوح کاملاً منصفانه و تصادفی است و سطح دشواری فقط هوش استراتژیک را تغییر می‌دهد.',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.ivoryDark,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.play_arrow_rounded, size: 26),
                        label: const Text(AppStrings.startGame),
                        onPressed: () async {
                          audio.play(GameSound.buttonTap);
                          await ref
                              .read(gameControllerProvider.notifier)
                              .startNewMatch(_selected);
                          if (!context.mounted) return;
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) => const GameTableScreen(),
                            ),
                          );
                        },
                      ),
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
}

class _DifficultyCard extends StatelessWidget {
  const _DifficultyCard({
    required this.difficulty,
    required this.selected,
    required this.onTap,
  });

  final AiDifficulty difficulty;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon {
    switch (difficulty) {
      case AiDifficulty.easy:
        return Icons.spa_rounded;
      case AiDifficulty.normal:
        return Icons.balance_rounded;
      case AiDifficulty.hard:
        return Icons.psychology_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AppColors.turquoise.withValues(alpha: 0.32)
          : AppColors.panelSurface.withValues(alpha: 0.82),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected
                  ? AppColors.goldLight
                  : AppColors.gold.withValues(alpha: 0.28),
              width: selected ? 2.0 : 1.1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.gold
                      : AppColors.deepTealLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _icon,
                  color: selected ? AppColors.walnutDark : AppColors.goldLight,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      difficulty.persianName,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: selected ? AppColors.goldLight : AppColors.ivory,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      difficulty.description,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.ivoryDark,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? AppColors.goldLight : AppColors.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
