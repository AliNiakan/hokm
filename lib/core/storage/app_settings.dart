import 'package:hokm/features/game/presentation/widgets/card_widget.dart';

/// سرعت انیمیشن‌های بازی
enum AnimationSpeed {
  slow,
  normal,
  fast;

  double get multiplier {
    switch (this) {
      case AnimationSpeed.slow:
        return 1.45;
      case AnimationSpeed.normal:
        return 1.0;
      case AnimationSpeed.fast:
        return 0.6;
    }
  }

  static AnimationSpeed fromJson(String value) =>
      AnimationSpeed.values.firstWhere(
        (s) => s.name == value,
        orElse: () => AnimationSpeed.normal,
      );
}

/// تنظیمات ذخیره‌شونده کاربر
class AppSettings {
  const AppSettings({
    this.soundEnabled = true,
    this.musicEnabled = false,
    this.animationSpeed = AnimationSpeed.normal,
    this.reduceAnimations = false,
    this.cardBackStyle = CardBackStyle.turquoise,
  });

  final bool soundEnabled;
  final bool musicEnabled;
  final AnimationSpeed animationSpeed;
  final bool reduceAnimations;
  final CardBackStyle cardBackStyle;

  AppSettings copyWith({
    bool? soundEnabled,
    bool? musicEnabled,
    AnimationSpeed? animationSpeed,
    bool? reduceAnimations,
    CardBackStyle? cardBackStyle,
  }) =>
      AppSettings(
        soundEnabled: soundEnabled ?? this.soundEnabled,
        musicEnabled: musicEnabled ?? this.musicEnabled,
        animationSpeed: animationSpeed ?? this.animationSpeed,
        reduceAnimations: reduceAnimations ?? this.reduceAnimations,
        cardBackStyle: cardBackStyle ?? this.cardBackStyle,
      );

  Map<String, dynamic> toJson() => {
        'soundEnabled': soundEnabled,
        'musicEnabled': musicEnabled,
        'animationSpeed': animationSpeed.name,
        'reduceAnimations': reduceAnimations,
        'cardBackStyle': cardBackStyle.name,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        musicEnabled: json['musicEnabled'] as bool? ?? false,
        animationSpeed:
            AnimationSpeed.fromJson(json['animationSpeed'] as String? ?? 'normal'),
        reduceAnimations: json['reduceAnimations'] as bool? ?? false,
        cardBackStyle: CardBackStyle.values.firstWhere(
          (s) => s.name == (json['cardBackStyle'] as String? ?? 'turquoise'),
          orElse: () => CardBackStyle.turquoise,
        ),
      );
}
