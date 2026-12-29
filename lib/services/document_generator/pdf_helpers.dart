import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thehammer_docs/core/platform/file_bytes.dart';

class PdfArialFonts {
  const PdfArialFonts({required this.regular, required this.bold});

  final pw.Font regular;
  final pw.Font bold;
}

class PdfHelpers {
  PdfHelpers._();

  static const String regularFontAsset = 'assets/fonts/ARIAL.TTF';
  static const String boldFontAsset = 'assets/fonts/ARIALBD.TTF';

  static Future<PdfArialFonts> loadArialFonts() async {
    final regularData = await _loadFontBytes(regularFontAsset);
    final boldData = await _loadFontBytes(boldFontAsset);
    return PdfArialFonts(
      regular: pw.Font.ttf(regularData),
      bold: pw.Font.ttf(boldData),
    );
  }

  static Future<ByteData> _loadFontBytes(String assetPath) async {
    try {
      return await rootBundle.load(assetPath);
    } catch (_) {
      final bytes = await readFileBytesIfExists(assetPath);
      if (bytes != null) {
        return ByteData.sublistView(bytes);
      }
      rethrow;
    }
  }

  static final RegExp _arabicCharRegex = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]',
  );
  static final RegExp _latinOrDigitRegex = RegExp(r'[A-Za-z0-9]');

  static bool containsArabic(String text) => _arabicCharRegex.hasMatch(text);
  static bool containsLatinOrDigit(String text) =>
      _latinOrDigitRegex.hasMatch(text);

  /// Splits mixed Arabic + Latin/number text into directional runs so English
  /// model numbers, serial numbers, and units (GPM, Bar, HP) never reverse or
  /// scramble inside RTL Arabic lines.
  static List<BidiSegment> splitBidiSegments(String input) {
    if (input.isEmpty) return const [];

    if (!containsArabic(input)) {
      return [BidiSegment(text: input, isRtl: false)];
    }
    if (!containsLatinOrDigit(input)) {
      return [BidiSegment(text: input, isRtl: true)];
    }

    final tokens = RegExp(
      r'\S+|\s+',
    ).allMatches(input).map((m) => m.group(0)!).toList();
    final segments = <BidiSegment>[];

    bool isTokenLtr(String token) {
      if (token.trim().isEmpty) return false;
      return !containsArabic(token) && containsLatinOrDigit(token);
    }

    bool isNeutralConnector(String token) {
      final t = token.trim();
      return t.isNotEmpty &&
          !containsArabic(t) &&
          !containsLatinOrDigit(t) &&
          RegExp(r'^[&/\-+.,:_#()]+$').hasMatch(t);
    }

    bool hasUpcomingLtrBeforeArabic(int startIdx) {
      for (var k = startIdx; k < tokens.length; k++) {
        final tk = tokens[k];
        if (tk.trim().isEmpty || isNeutralConnector(tk)) continue;
        return isTokenLtr(tk);
      }
      return false;
    }

    var currentBuffer = StringBuffer();
    bool? currentRtl;

    void flush() {
      if (currentBuffer.isNotEmpty && currentRtl != null) {
        segments.add(
          BidiSegment(text: currentBuffer.toString(), isRtl: currentRtl),
        );
        currentBuffer.clear();
      }
    }

    for (var i = 0; i < tokens.length; i++) {
      final tok = tokens[i];
      if (tok.trim().isEmpty) {
        final prevIsLtr = currentRtl == false;
        final nextIsLtr = hasUpcomingLtrBeforeArabic(i + 1);
        if (prevIsLtr && nextIsLtr) {
          currentBuffer.write(tok);
        } else if (currentRtl == true) {
          currentBuffer.write(tok);
        } else {
          flush();
          currentRtl = true;
          currentBuffer.write(tok);
        }
        continue;
      }

      if (isNeutralConnector(tok) &&
          currentRtl == false &&
          hasUpcomingLtrBeforeArabic(i + 1)) {
        currentBuffer.write(tok);
        continue;
      }

      final tokRtl = !isTokenLtr(tok);
      if (currentRtl == null) {
        currentRtl = tokRtl;
        currentBuffer.write(tok);
      } else if (currentRtl == tokRtl) {
        currentBuffer.write(tok);
      } else {
        flush();
        currentRtl = tokRtl;
        currentBuffer.write(tok);
      }
    }
    flush();

    return segments;
  }

  /// Renders pure RTL, pure LTR, or mixed Arabic/English text cleanly without
  /// losing whitespace at directional boundaries.
  static pw.Widget buildBidiText(
    String text, {
    required pw.TextStyle style,
    pw.TextAlign textAlign = pw.TextAlign.right,
    bool forceRtlBase = true,
    int? maxLines,
  }) {
    if (text.isEmpty) {
      return pw.SizedBox.shrink();
    }

    if (!containsArabic(text)) {
      return pw.Text(
        text,
        style: style,
        textAlign: textAlign,
        textDirection: pw.TextDirection.ltr,
        maxLines: maxLines,
      );
    }

    if (!containsLatinOrDigit(text)) {
      return pw.Text(
        text,
        style: style,
        textAlign: textAlign,
        textDirection: pw.TextDirection.rtl,
        maxLines: maxLines,
      );
    }

    final segments = splitBidiSegments(text);
    final spaceWidth = (style.fontSize ?? 12.0) * 0.28;

    final children = <pw.InlineSpan>[];
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      final hasLeadingSpace = RegExp(r'^\s').hasMatch(seg.text);
      final hasTrailingSpace = RegExp(r'\s$').hasMatch(seg.text);
      final core = seg.text.trim();

      if (hasLeadingSpace && i > 0) {
        children.add(pw.WidgetSpan(child: pw.SizedBox(width: spaceWidth)));
      }
      if (core.isNotEmpty) {
        children.add(
          pw.WidgetSpan(
            baseline: 0,
            child: pw.Text(
              core,
              style: style,
              textDirection: seg.isRtl
                  ? pw.TextDirection.rtl
                  : pw.TextDirection.ltr,
            ),
          ),
        );
      }
      if (hasTrailingSpace && i < segments.length - 1) {
        children.add(pw.WidgetSpan(child: pw.SizedBox(width: spaceWidth)));
      }
    }

    return pw.RichText(
      textDirection: forceRtlBase ? pw.TextDirection.rtl : pw.TextDirection.ltr,
      textAlign: textAlign,
      maxLines: maxLines,
      text: pw.TextSpan(style: style, children: children),
    );
  }

  /// Renders a solid, continuous underline under RTL Arabic text (avoiding
  /// `pdf` package's per-word underline gaps in RTL spans).
  static pw.Widget underlinedRtlText(
    String text, {
    required pw.TextStyle style,
    pw.TextAlign textAlign = pw.TextAlign.right,
    double borderWidth = 0.85,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 1.0),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: black, width: borderWidth),
        ),
      ),
      child: pw.Text(
        text,
        textDirection: pw.TextDirection.rtl,
        textAlign: textAlign,
        style: style,
      ),
    );
  }

  static double adaptiveFontSize({
    required String text,
    required double baseSize,
    required double minSize,
    required int softThreshold,
    required int hardThreshold,
  }) {
    final len = text.trim().length;
    if (len <= softThreshold) return baseSize;
    if (len >= hardThreshold) return minSize;
    final ratio = (len - softThreshold) / (hardThreshold - softThreshold);
    return baseSize - (baseSize - minSize) * ratio;
  }

  static const PdfColor black = PdfColor.fromInt(0xFF000000);
  static const PdfColor headerShade = PdfColor.fromInt(0xFFF2F2F2);
}

class BidiSegment {
  const BidiSegment({required this.text, required this.isRtl});

  final String text;
  final bool isRtl;
}
