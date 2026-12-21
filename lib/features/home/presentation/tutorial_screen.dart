import 'package:flutter/material.dart';
import 'package:hokm/core/constants/app_colors.dart';
import 'package:hokm/core/constants/app_strings.dart';
import 'package:hokm/features/game/presentation/widgets/persian_pattern_background.dart';

/// راهنمای ساده و سریع قوانین بازی حکم
class TutorialScreen extends StatelessWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final steps = const [
      (
        icon: Icons.groups_rounded,
        title: 'تیم‌ها و هدف بازی',
        body:
            'حکم با ۴ بازیکن در ۲ تیم برگزار می‌شود. بازیکن روبه‌روی شما یار شماست. هر تیمی که زودتر به ۷ امتیاز (دست) برسد برنده کل بازی است.',
      ),
      (
        icon: Icons.workspace_premium_rounded,
        title: 'حاکم و انتخاب خال حکم',
        body:
            'در ابتدای هر دست ۵ برگ به هر بازیکن داده می‌شود. حاکم با دیدن ۵ برگ خود، یکی از خال‌های پیک، دل، خشت یا گشنیز را به‌عنوان «حکم» انتخاب می‌کند. سپس ۸ برگ باقی‌مانده پخش می‌شود.',
      ),
      (
        icon: Icons.style_rounded,
        title: 'قانون خال زمین و بریدن',
        body:
            'نفر اول دور یک برگ می‌اندازد. سایرین اگر از همان خال دارند، حتماً باید آن خال را بازی کنند. اگر ندارید، می‌توانید با برگ «حکم» دور را ببرید یا برگ دیگری بیندازید.',
      ),
      (
        icon: Icons.emoji_events_rounded,
        title: 'امتیازدهی و کت',
        body:
            'هر تیمی که ۷ دور را ببرد برنده دست است و ۱ امتیاز می‌گیرد. اگر تیم حریف حتی یک دور هم نبرد، «کت» شده است (۲ امتیاز؛ و اگر تیم حاکم کت شود ۳ امتیاز).',
      ),
      (
        icon: Icons.lightbulb_rounded,
        title: 'پیشنهاد حرکت',
        body:
            'در نوبت خود می‌توانید از دکمه «پیشنهاد» در بالای میز استفاده کنید تا یک حرکت هوشمندانه به شما نمایش داده شود. این قابلیت هیچ برگ پنهانی را لو نمی‌دهد.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.deepTealDark,
        title: const Text(AppStrings.tutorial),
        centerTitle: true,
      ),
      body: PersianPatternBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: steps.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == steps.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(AppStrings.understood),
                      ),
                    );
                  }
                  final step = steps[index];
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.panelSurface.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.turquoise.withValues(alpha: 0.32),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(step.icon, color: AppColors.goldLight),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                step.body,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.ivoryDark,
                                  height: 1.65,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
