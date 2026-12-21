import 'package:hokm/core/constants/app_strings.dart';

/// چهار خال استاندارد بازی حکم
enum Suit {
  spades,
  hearts,
  diamonds,
  clubs;

  String get persianName {
    switch (this) {
      case Suit.spades:
        return AppStrings.spades;
      case Suit.hearts:
        return AppStrings.hearts;
      case Suit.diamonds:
        return AppStrings.diamonds;
      case Suit.clubs:
        return AppStrings.clubs;
    }
  }

  String get symbol {
    switch (this) {
      case Suit.spades:
        return '♠';
      case Suit.hearts:
        return '♥';
      case Suit.diamonds:
        return '♦';
      case Suit.clubs:
        return '♣';
    }
  }

  bool get isRed => this == Suit.hearts || this == Suit.diamonds;

  static Suit fromJson(String value) {
    return Suit.values.firstWhere(
      (s) => s.name == value,
      orElse: () => Suit.spades,
    );
  }
}
