import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/platform/file_bytes.dart';
import 'package:thehammer_docs/core/utils/id_image_data.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/pdf_helpers.dart';

/// Generates the authorization letter (تفويض) PDF, closely matching the
/// company Word template `authorization_certificate_template.docx`:
///
/// - A4 page (11906 x 16838 dxa), margins top 1814 / right+left 1134 /
///   bottom 1020 dxa.
/// - Traditional Arabic in the template; Arial is used here like the
///   fire-pump generator, at the template's point sizes (title 22 bold
///   underlined, addressee 16 bold, body 15, fields 15 bold).
/// - Borderless 2-column table at the bottom: ID-card image
///   (2591435 x 1667510 EMU = 204 x 131.3 pt) on the right, signature/stamp
///   block on the left.
class AuthorizationPdfGenerator
    implements DocumentGenerator<AuthorizationCertificate> {
  AuthorizationPdfGenerator({
    PdfArialFonts? fonts,
    Uint8List? defaultIdImageBytes,
  }) : _injectedFonts = fonts,
       _injectedDefaultIdImageBytes = defaultIdImageBytes;

  final PdfArialFonts? _injectedFonts;
  final Uint8List? _injectedDefaultIdImageBytes;

  static const PdfPageFormat pageFormat = PdfPageFormat(
    595.3, // 11906 dxa
    841.9, // 16838 dxa
    marginTop: 90.7, // 1814 dxa
    marginBottom: 51.0, // 1020 dxa
    marginLeft: 56.7, // 1134 dxa
    marginRight: 56.7, // 1134 dxa
  );

  static const double _idImageWidth = 204.0;
  static const double _idImageHeight = 131.3;

  // Original static Arabic texts preserved verbatim from the template.
  static const String _titleText = 'تفويض';
  static const String _addresseeText =
      'السيد اللواء مدير الادارة العامة للحماية المدنية';
  static const String _greetingText = 'تحية طيبة وبعد ،،،';
  static const String _purposeText =
      'وذلك لاستلام شهادة اختبار طلمبات الخاصة بمشروع';
  static const String _closingText = 'وتفضلوا بقبول فائق الاحترام ،،';
  static const String _approverText = 'المفوض / يعتمد';
  static const String _signatureText =
      'التوقيع والختم : ..............................';

  @override
  Future<Uint8List> generatePdf(AuthorizationCertificate certificate) async {
    final fonts = _injectedFonts ?? await PdfHelpers.loadArialFonts();
    final idImageBytes = await _loadIdImageBytes(certificate);

    final doc = pw.Document(
      title: AppConstants.authorizationDocTitle,
      author: 'THEHAMMER Docs',
    );

    final baseBold = pw.TextStyle(
      font: fonts.bold,
      fontBold: fonts.bold,
      fontNormal: fonts.regular,
      color: PdfHelpers.black,
      lineSpacing: 3.75, // template line spacing 300/240 = 1.25 at 15 pt
    );
    final baseRegular = pw.TextStyle(
      font: fonts.regular,
      fontBold: fonts.bold,
      fontNormal: fonts.regular,
      color: PdfHelpers.black,
      lineSpacing: 3.75,
    );

    final person = certificate.authorizedPerson;
    final companyLine =
        'فوضنا نحن ${certificate.companyName.trim()} ، سجل تجاري : '
        '${AppValidators.toArabicIndicDigits(certificate.commercialRegister.trim())}';
    final personLine =
        'السيد / ${person.name.trim()} ، رقم قومي : '
        '${AppValidators.toArabicIndicDigits(person.nationalId.trim())}';

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Title (22 pt bold underlined, centered, before 6 / after 18)
              pw.SizedBox(height: 6.0),
              pw.Center(
                child: PdfHelpers.underlinedRtlText(
                  _titleText,
                  style: baseBold.copyWith(fontSize: 22.0),
                  textAlign: pw.TextAlign.center,
                  borderWidth: 1.2,
                ),
              ),
              pw.SizedBox(height: 18.0),

              // Addressee (16 pt bold, right aligned, after 12)
              _rightText(_addresseeText, baseBold.copyWith(fontSize: 16.0)),
              pw.SizedBox(height: 12.0),

              // Greeting (15 pt bold, centered, after 14)
              pw.Center(
                child: pw.Text(
                  _greetingText,
                  textDirection: pw.TextDirection.rtl,
                  textAlign: pw.TextAlign.center,
                  style: baseBold.copyWith(fontSize: 15.0),
                ),
              ),
              pw.SizedBox(height: 14.0),

              // Company authorization line (15 pt regular, after 10)
              _rightText(companyLine, baseRegular.copyWith(fontSize: 15.0)),
              pw.SizedBox(height: 10.0),

              // Authorized person line (15 pt regular, after 10)
              _rightText(personLine, baseRegular.copyWith(fontSize: 15.0)),
              pw.SizedBox(height: 10.0),

              // Purpose line (15 pt regular, after 14)
              _rightText(_purposeText, baseRegular.copyWith(fontSize: 15.0)),
              pw.SizedBox(height: 14.0),

              // Variable fields (15 pt bold, after 12 each)
              _fieldLine(
                label: 'رقم المشروع :',
                value: certificate.projectNumber,
                style: baseBold.copyWith(fontSize: 15.0),
              ),
              pw.SizedBox(height: 12.0),
              _fieldLine(
                label: 'اسم المشروع :',
                value: certificate.projectName,
                style: baseBold.copyWith(fontSize: 15.0),
              ),
              pw.SizedBox(height: 12.0),
              _pumpsFieldLine(
                label: 'الطلمبات :',
                value: certificate.pumpsDescription,
                style: baseBold.copyWith(fontSize: 15.0),
              ),

              // Closing (15 pt bold, centered, before 16 / after 18)
              pw.SizedBox(height: 16.0),
              pw.Center(
                child: pw.Text(
                  _closingText,
                  textDirection: pw.TextDirection.rtl,
                  textAlign: pw.TextAlign.center,
                  style: baseBold.copyWith(fontSize: 15.0),
                ),
              ),
              pw.SizedBox(height: 18.0),

              // Bottom table: ID image (right) + signature/stamp (left)
              _buildBottomBlock(idImageBytes, baseBold, baseRegular),
            ],
          ),
        ),
      ),
    );

    return doc.save();
  }

  pw.Widget _rightText(String text, pw.TextStyle style) {
    // Explicit content width (A4 width minus template margins) so long
    // lines wrap like they do in Word instead of overflowing the page.
    // The pdf package under-measures long Arabic lines, so shrink long
    // lines (e.g. the company line) instead of letting them overflow.
    final effectiveStyle = style.copyWith(
      fontSize: PdfHelpers.adaptiveFontSize(
        text: text,
        baseSize: style.fontSize ?? 15.0,
        minSize: 11.0,
        softThreshold: 52,
        hardThreshold: 85,
      ),
    );
    return pw.SizedBox(
      width: 481.9,
      child: PdfHelpers.buildBidiText(
        text,
        style: effectiveStyle,
        textAlign: pw.TextAlign.right,
      ),
    );
  }

  pw.Widget _fieldLine({
    required String label,
    required String value,
    required pw.TextStyle style,
  }) {
    final trimmed = value.trim();
    final effectiveStyle = style.copyWith(
      fontSize: PdfHelpers.adaptiveFontSize(
        text: trimmed,
        baseSize: style.fontSize ?? 15.0,
        minSize: 11.0,
        softThreshold: 45,
        hardThreshold: 100,
      ),
    );

    // Logical RTL order: [Label] -> [Value]
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, textDirection: pw.TextDirection.rtl, style: style),
        pw.SizedBox(width: 8.0),
        pw.Expanded(
          child: trimmed.isEmpty
              ? pw.SizedBox.shrink()
              : PdfHelpers.buildBidiText(
                  trimmed,
                  style: effectiveStyle,
                  textAlign: pw.TextAlign.right,
                  maxLines: 3,
                ),
        ),
      ],
    );
  }

  /// Pumps description can be a long multi-line text (e.g. prefilled from
  /// a fire-pump request: one line per pump system). Render each line
  /// separately so system lines stay intact, shrink the font for long
  /// descriptions, and allow enough wrapped lines that nothing is cut off
  /// before the closing / ID-image block.
  pw.Widget _pumpsFieldLine({
    required String label,
    required String value,
    required pw.TextStyle style,
  }) {
    final trimmed = value.trim();
    final effectiveStyle = style.copyWith(
      fontSize: PdfHelpers.adaptiveFontSize(
        text: trimmed,
        baseSize: style.fontSize ?? 15.0,
        minSize: 10.5,
        softThreshold: 60,
        hardThreshold: 220,
      ),
    );
    final lines = trimmed
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(label, textDirection: pw.TextDirection.rtl, style: style),
        pw.SizedBox(width: 8.0),
        pw.Expanded(
          child: lines.isEmpty
              ? pw.SizedBox.shrink()
              : pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    for (final line in lines)
                      PdfHelpers.buildBidiText(
                        line,
                        style: effectiveStyle,
                        textAlign: pw.TextAlign.right,
                        maxLines: 4,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  pw.Widget _buildBottomBlock(
    Uint8List? idImageBytes,
    pw.TextStyle baseBold,
    pw.TextStyle baseRegular,
  ) {
    // Logical RTL order (Right -> Left): [ID image 269.3 pt] -> [Signature 212.6 pt]
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 269.3,
          child: pw.Align(
            alignment: pw.Alignment.centerRight,
            child: idImageBytes == null
                ? pw.SizedBox(width: _idImageWidth, height: _idImageHeight)
                : pw.Image(
                    pw.MemoryImage(idImageBytes),
                    width: _idImageWidth,
                    height: _idImageHeight,
                    fit: pw.BoxFit.cover,
                  ),
          ),
        ),
        pw.SizedBox(
          width: 212.6,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              // before 12 / after 24 in the template
              pw.SizedBox(height: 12.0),
              pw.Text(
                _approverText,
                textDirection: pw.TextDirection.rtl,
                textAlign: pw.TextAlign.center,
                style: baseBold.copyWith(fontSize: 15.0),
              ),
              pw.SizedBox(height: 42.0),
              pw.Text(
                _signatureText,
                textDirection: pw.TextDirection.rtl,
                textAlign: pw.TextAlign.center,
                style: baseRegular.copyWith(fontSize: 14.0),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Loads the custom ID image when one was picked and still exists,
  /// otherwise the bundled default extracted from the Word template.
  Future<Uint8List?> _loadIdImageBytes(
    AuthorizationCertificate certificate,
  ) async {
    final customPath = certificate.authorizedPerson.idImagePath.trim();
    if (customPath.isNotEmpty) {
      // Web stores the picked image inline as a data URI; mobile stores
      // a file path inside app storage.
      final inline = IdImageData.tryDecode(customPath);
      if (inline != null) return inline;
      final bytes = await readFileBytesIfExists(customPath);
      if (bytes != null) return bytes;
    }
    if (_injectedDefaultIdImageBytes != null) {
      return _injectedDefaultIdImageBytes;
    }
    try {
      final data = await rootBundle.load(
        AppConstants.defaultAuthorizedIdImageAsset,
      );
      return data.buffer.asUint8List();
    } catch (_) {
      return readFileBytesIfExists(AppConstants.defaultAuthorizedIdImageAsset);
    }
  }
}
