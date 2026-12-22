import 'package:flutter/material.dart';

/// لوگوی رسمی فارسی «حکم» برگرفته از دارایی نهایی با حفظ تناسب و شفافیت
class PersianShamsehLogo extends StatelessWidget {
  const PersianShamsehLogo({super.key, this.size = 128});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/logos/hokm_logo_full.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
