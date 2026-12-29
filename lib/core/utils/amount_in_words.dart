/// Converts a monetary amount to Arabic words (Egyptian style), e.g.
/// 1250 -> "ألف ومائتان وخمسون جنيهاً مصرياً".
class AmountInWords {
  AmountInWords._();

  static const _ones = [
    '',
    'واحد',
    'اثنان',
    'ثلاثة',
    'أربعة',
    'خمسة',
    'ستة',
    'سبعة',
    'ثمانية',
    'تسعة',
    'عشرة',
    'أحد عشر',
    'اثنا عشر',
    'ثلاثة عشر',
    'أربعة عشر',
    'خمسة عشر',
    'ستة عشر',
    'سبعة عشر',
    'ثمانية عشر',
    'تسعة عشر',
  ];
  static const _tens = [
    '',
    '',
    'عشرون',
    'ثلاثون',
    'أربعون',
    'خمسون',
    'ستون',
    'سبعون',
    'ثمانون',
    'تسعون',
  ];
  static const _hundreds = [
    '',
    'مائة',
    'مائتان',
    'ثلاثمائة',
    'أربعمائة',
    'خمسمائة',
    'ستمائة',
    'سبعمائة',
    'ثمانمائة',
    'تسعمائة',
  ];

  static String _under1000(int n) {
    final parts = <String>[];
    final h = n ~/ 100;
    final rest = n % 100;
    if (h > 0) parts.add(_hundreds[h]);
    if (rest > 0) {
      if (rest < 20) {
        parts.add(_ones[rest]);
      } else {
        final o = rest % 10;
        final t = rest ~/ 10;
        parts.add(o == 0 ? _tens[t] : '${_ones[o]} و${_tens[t]}');
      }
    }
    return parts.join(' و');
  }

  static String _scale(
    int n,
    String singular,
    String dual,
    String few,
    String many,
  ) {
    if (n == 1) return singular;
    if (n == 2) return dual;
    if (n >= 3 && n <= 10) return '${_under1000(n)} $few';
    return '${_under1000(n)} $many';
  }

  /// Words for a non-negative integer (supports up to billions).
  static String integerToArabic(int n) {
    if (n == 0) return 'صفر';
    if (n < 0) return 'سالب ${integerToArabic(-n)}';
    final parts = <String>[];
    final billions = n ~/ 1000000000;
    final millions = (n % 1000000000) ~/ 1000000;
    final thousands = (n % 1000000) ~/ 1000;
    final rest = n % 1000;
    if (billions > 0) {
      parts.add(_scale(billions, 'مليار', 'ملياران', 'مليارات', 'ملياراً'));
    }
    if (millions > 0) {
      parts.add(_scale(millions, 'مليون', 'مليونان', 'ملايين', 'مليوناً'));
    }
    if (thousands > 0) {
      parts.add(_scale(thousands, 'ألف', 'ألفان', 'آلاف', 'ألفاً'));
    }
    if (rest > 0) parts.add(_under1000(rest));
    return parts.join(' و');
  }

  /// Full amount phrase for the offer subtotal line, e.g.
  /// "فقط مائة ألف جنيه مصري لا غير" or with piasters when needed.
  static String egpInWords(double amount) {
    final rounded = (amount * 100).round();
    final pounds = rounded ~/ 100;
    final piasters = rounded % 100;
    final buffer = StringBuffer('فقط ');
    if (pounds == 0 && piasters == 0) {
      buffer.write('صفر جنيه مصري');
    } else {
      if (pounds > 0) {
        buffer.write('${integerToArabic(pounds)} جنيه مصري');
      }
      if (piasters > 0) {
        if (pounds > 0) buffer.write(' و');
        buffer.write('${integerToArabic(piasters)} قرشاً');
      }
    }
    buffer.write(' لا غير');
    return buffer.toString();
  }

  /// Formats money with thousands separators, dropping trailing ".00".
  static String formatMoney(double amount) {
    final rounded = (amount * 100).round() / 100;
    final isWhole = rounded == rounded.truncateToDouble();
    final fixed = rounded.toStringAsFixed(isWhole ? 0 : 2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAll('-', '');
    final buf = StringBuffer();
    for (var i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) buf.write(',');
      buf.write(intPart[i]);
    }
    final sign = fixed.startsWith('-') ? '-' : '';
    return parts.length > 1 ? '$sign$buf.${parts[1]}' : '$sign$buf';
  }
}
