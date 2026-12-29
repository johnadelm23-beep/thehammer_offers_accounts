import 'package:intl/intl.dart';

class ArabicFormatters {
  ArabicFormatters._();

  static const String fallbackPdfBaseName = 'طلب اختبار مضخات حريق';

  static String formatDateTime(DateTime date) {
    return DateFormat('d MMMM yyyy - hh:mm a', 'ar').format(date);
  }

  static String formatShortDate(DateTime date) {
    return DateFormat('d MMMM yyyy', 'ar').format(date);
  }

  static String formatFileSize(int bytes) {
    if (bytes <= 0) return '0 بايت';
    if (bytes < 1024) return '$bytes بايت';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} كيلوبايت';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(2)} ميجابايت';
  }

  /// Preserves Arabic and English letters, digits, and single spaces while
  /// stripping characters that are invalid in Android/filesystem filenames.
  static String sanitizeFileName(String input) {
    final cleaned = input
        .replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim()
        .replaceAll(RegExp(r'^\.+|\.+$'), '')
        .trim();

    if (cleaned.isEmpty) {
      return fallbackPdfBaseName;
    }

    if (cleaned.length <= 100) {
      return cleaned;
    }

    return cleaned.substring(0, 100).trim();
  }
}
