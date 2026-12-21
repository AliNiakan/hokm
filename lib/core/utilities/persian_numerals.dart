/// تبدیل اعداد لاتین به فارسی و فرمت‌دهی متون عددی
abstract final class PersianNumerals {
  static const List<String> _digits = [
    '۰',
    '۱',
    '۲',
    '۳',
    '۴',
    '۵',
    '۶',
    '۷',
    '۸',
    '۹',
  ];

  static String fromInt(int value) => fromString(value.toString());

  static String fromString(String input) {
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(_digits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }
}
