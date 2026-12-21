/// رتبه‌های کارت در بازی حکم (از ۲ تا آس)
enum Rank {
  two(2, '۲'),
  three(3, '۳'),
  four(4, '۴'),
  five(5, '۵'),
  six(6, '۶'),
  seven(7, '۷'),
  eight(8, '۸'),
  nine(9, '۹'),
  ten(10, '۱۰'),
  jack(11, 'س'),
  queen(12, 'ب'),
  king(13, 'ش'),
  ace(14, 'آ');

  const Rank(this.strength, this.persianLabel);

  /// قدرت عددی کارت (۲ ضعیف‌ترین، ۱۴ یعنی آس قوی‌ترین)
  final int strength;

  /// برچسب کوتاه فارسی روی کارت
  final String persianLabel;

  String get fullPersianName {
    switch (this) {
      case Rank.ace:
        return 'آس';
      case Rank.king:
        return 'شاه';
      case Rank.queen:
        return 'بی‌بی';
      case Rank.jack:
        return 'سرباز';
      default:
        return persianLabel;
    }
  }

  static Rank fromStrength(int strength) {
    return Rank.values.firstWhere(
      (r) => r.strength == strength,
      orElse: () => Rank.two,
    );
  }

  static Rank fromJson(String value) {
    return Rank.values.firstWhere(
      (r) => r.name == value,
      orElse: () => Rank.two,
    );
  }
}
