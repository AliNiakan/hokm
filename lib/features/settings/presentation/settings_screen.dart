import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/core/storage/app_settings.dart';
import 'package:hokm/features/game/presentation/providers/game_providers.dart';
import 'package:hokm/features/game/presentation/widgets/card_widget.dart';
import 'package:hokm/features/game/presentation/widgets/persian_pattern_background.dart';

/// صفحه تنظیمات بازی حکم
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepTealDark,
        title: const Text(AppStrings.settings),
        centerTitle: true,
      ),
      body: PersianPatternBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _SectionCard(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: const Text(AppStrings.soundEffects),
                          secondary: const Icon(
                            Icons.volume_up_rounded,
                            color: AppColors.goldLight,
                          ),
                          value: settings.soundEnabled,
                          onChanged: (v) =>
                              notifier.update(settings.copyWith(soundEnabled: v)),
                        ),
                        const Divider(color: AppColors.panelBorder, height: 1),
                        SwitchListTile(
                          title: const Text(AppStrings.music),
                          subtitle: const Text(
                            'در به‌روزرسانی‌های آینده فعال می‌شود',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.mutedText,
                            ),
                          ),
                          secondary: const Icon(
                            Icons.music_note_rounded,
                            color: AppColors.goldLight,
                          ),
                          value: settings.musicEnabled,
                          onChanged: (v) =>
                              notifier.update(settings.copyWith(musicEnabled: v)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.animationSpeed,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<AnimationSpeed>(
                            segments: const [
                              ButtonSegment(
                                value: AnimationSpeed.slow,
                                label: Text(AppStrings.speedSlow),
                              ),
                              ButtonSegment(
                                value: AnimationSpeed.normal,
                                label: Text(AppStrings.speedNormal),
                              ),
                              ButtonSegment(
                                value: AnimationSpeed.fast,
                                label: Text(AppStrings.speedFast),
                              ),
                            ],
                            selected: {settings.animationSpeed},
                            onSelectionChanged: (sel) => notifier.update(
                              settings.copyWith(animationSpeed: sel.first),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(AppStrings.reduceAnimations),
                            value: settings.reduceAnimations,
                            onChanged: (v) => notifier.update(
                              settings.copyWith(reduceAnimations: v),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.cardStyle,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.goldLight,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _StyleChoice(
                                label: AppStrings.styleTurquoise,
                                style: CardBackStyle.turquoise,
                                selected:
                                    settings.cardBackStyle == CardBackStyle.turquoise,
                                onTap: () => notifier.update(
                                  settings.copyWith(
                                    cardBackStyle: CardBackStyle.turquoise,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _StyleChoice(
                                label: AppStrings.styleBurgundy,
                                style: CardBackStyle.burgundy,
                                selected:
                                    settings.cardBackStyle == CardBackStyle.burgundy,
                                onTap: () => notifier.update(
                                  settings.copyWith(
                                    cardBackStyle: CardBackStyle.burgundy,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              _StyleChoice(
                                label: AppStrings.styleGold,
                                style: CardBackStyle.gold,
                                selected:
                                    settings.cardBackStyle == CardBackStyle.gold,
                                onTap: () => notifier.update(
                                  settings.copyWith(
                                    cardBackStyle: CardBackStyle.gold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SectionCard(
                    child: const ListTile(
                      leading: Icon(
                        Icons.language_rounded,
                        color: AppColors.goldLight,
                      ),
                      title: Text(AppStrings.language),
                      subtitle: Text(
                        AppStrings.persianLang,
                        style: TextStyle(color: AppColors.mutedText),
                      ),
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.panelSurface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.35),
        ),
      ),
      child: child,
    );
  }
}

class _StyleChoice extends StatelessWidget {
  const _StyleChoice({
    required this.label,
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final CardBackStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: selected
                ? AppColors.turquoise.withValues(alpha: 0.25)
                : Colors.transparent,
            border: Border.all(
              color: selected
                  ? AppColors.goldLight
                  : AppColors.panelBorder,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                width: 40,
                height: 56,
                child: CustomPaint(
                  painter: _MiniBackPainter(style: style),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: selected ? AppColors.goldLight : AppColors.ivoryDark,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniBackPainter extends CustomPainter {
  _MiniBackPainter({required this.style});
  final CardBackStyle style;

  @override
  void paint(Canvas canvas, Size size) {
    final Color bg;
    switch (style) {
      case CardBackStyle.turquoise:
        bg = AppColors.turquoise;
      case CardBackStyle.burgundy:
        bg = AppColors.burgundy;
      case CardBackStyle.gold:
        bg = AppColors.walnutLight;
    }
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = bg);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = AppColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      6,
      Paint()..color = AppColors.goldLight,
    );
  }

  @override
  bool shouldRepaint(covariant _MiniBackPainter oldDelegate) =>
      oldDelegate.style != style;
}
