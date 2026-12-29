class AppValidators {
  AppValidators._();

  static final RegExp _numericRegex = RegExp(r'^\d+(\.\d+)?$');
  static final RegExp _digitsOnlyRegex = RegExp(r'^\d+$');

  /// Normalizes Arabic-Indic digits (`٠١٢٣٤٥٦٧٨٩`) and decimal separators to
  /// standard ASCII digits before numeric validation and PDF rendering.
  static String normalizeDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    const easternArabicIndic = '۰۱۲۳۴۵۶۷۸۹';
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      final idx1 = arabicIndic.indexOf(ch);
      if (idx1 != -1) {
        buffer.write(idx1);
        continue;
      }
      final idx2 = easternArabicIndic.indexOf(ch);
      if (idx2 != -1) {
        buffer.write(idx2);
        continue;
      }
      if (ch == '٫') {
        buffer.write('.');
        continue;
      }
      buffer.write(ch);
    }
    return buffer.toString();
  }

  static String? requiredField(String? value, String fieldLabel) {
    if (value == null || value.trim().isEmpty) {
      return 'حقل "$fieldLabel" مطلوب';
    }
    return null;
  }

  static String? optionalPositiveNumber(
    String? value, {
    required String fieldLabel,
    bool allowZero = false,
  }) {
    final trimmed = value == null ? '' : normalizeDigits(value.trim());
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('-')) {
      return 'لا يُسمح بقيم سالبة في "$fieldLabel"';
    }
    if (!_numericRegex.hasMatch(trimmed)) {
      return 'يرجى إدخال رقم صحيح أو عشري صالح في "$fieldLabel"';
    }
    final parsed = double.tryParse(trimmed);
    if (parsed == null) {
      return 'قيمة غير صالحة في "$fieldLabel"';
    }
    if (!allowZero && parsed <= 0) {
      return 'يجب أن تكون القيمة أكبر من صفر في "$fieldLabel"';
    }
    if (allowZero && parsed < 0) {
      return 'لا يُسمح بقيم سالبة في "$fieldLabel"';
    }
    return null;
  }

  static String? optionalNationalId(String? value) {
    final trimmed = value == null ? '' : normalizeDigits(value.trim());
    if (trimmed.isEmpty) return null;
    if (!_digitsOnlyRegex.hasMatch(trimmed)) {
      return 'رقم البطاقة يجب أن يحتوي على أرقام فقط';
    }
    if (trimmed.length != 14) {
      return 'رقم البطاقة يجب أن يتكون من 14 رقماً';
    }
    return null;
  }

  /// Like [optionalNationalId] but the value must be present (used for the
  /// authorized person on the authorization letter).
  static String? requiredNationalId(String? value) {
    final trimmed = value == null ? '' : normalizeDigits(value.trim());
    if (trimmed.isEmpty) {
      return 'حقل "الرقم القومي" مطلوب';
    }
    return optionalNationalId(trimmed);
  }

  /// Converts ASCII digits to Arabic-Indic digits (`٠١٢٣٤٥٦٧٨٩`), matching
  /// how the commercial register and national ID appear in the original
  /// authorization Word template.
  static String toArabicIndicDigits(String input) {
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      final digit = int.tryParse(ch);
      buffer.write(digit == null ? ch : arabicIndic[digit]);
    }
    return buffer.toString();
  }

  static String? optionalPhoneNumber(String? value) {
    final raw = value == null ? '' : normalizeDigits(value.trim());
    if (raw.isEmpty) return null;
    final cleaned = raw.replaceAll(RegExp(r'[\s\-()]'), '');
    final phonePattern = RegExp(r'^\+?\d{7,15}$');
    if (!phonePattern.hasMatch(cleaned)) {
      return 'يرجى إدخال رقم هاتف صحيح (من 7 إلى 15 رقماً)';
    }
    return null;
  }
}
