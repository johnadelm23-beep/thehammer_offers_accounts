import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/utils/amount_in_words.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/pdf_helpers.dart';

/// Generates the cash receipt (إيصال استلام نقدية) PDF as an official
/// formal document, matching the printed receipt book John photographed:
/// جنيه/قرش amount boxes at the top, centered title, red receipt
/// number, dotted field lines (استلمنا من / مبلغ وقدره on a shaded band /
/// نقدًا أو شيك رقم على بنك بتاريخ / وذلك نظير), then تحريرًا في and the
/// receiver signature block. Arabic RTL in Arial like the authorization
/// certificate generator.
class CashReceiptPdfGenerator implements DocumentGenerator<CashReceipt> {
  CashReceiptPdfGenerator({PdfArialFonts? fonts}) : _injectedFonts = fonts;

  final PdfArialFonts? _injectedFonts;

  static const PdfPageFormat pageFormat = PdfPageFormat(
    595.3, // A4
    841.9,
    marginTop: 56.7,
    marginBottom: 51.0,
    marginLeft: 56.7,
    marginRight: 56.7,
  );

  static const _red = PdfColor.fromInt(0xFFB91C1C);
  static const _shade = PdfColor.fromInt(0xFFE8E8E8);
  static const _lineGrey = PdfColor.fromInt(0xFF9E9E9E);

  @override
  Future<Uint8List> generatePdf(CashReceipt receipt) async {
    final fonts = _injectedFonts ?? await PdfHelpers.loadArialFonts();

    final doc = pw.Document(
      title: AppConstants.cashReceiptDocTitle,
      author: 'THEHAMMER Docs',
    );

    pw.TextStyle style({double size = 15, bool bold = true}) => pw.TextStyle(
      font: bold ? fonts.bold : fonts.regular,
      fontBold: fonts.bold,
      fontNormal: fonts.regular,
      color: PdfHelpers.black,
      fontSize: size,
      lineSpacing: 3.75,
    );

    pw.Widget rtlText(
      String text, {
      double size = 15,
      bool bold = true,
      pw.TextAlign align = pw.TextAlign.right,
      PdfColor? color,
    }) {
      final base = style(size: size, bold: bold);
      final effective = base.copyWith(
        fontSize: PdfHelpers.adaptiveFontSize(
          text: text,
          baseSize: size,
          minSize: 11,
          softThreshold: 48,
          hardThreshold: 95,
        ),
        color: color,
      );
      return PdfHelpers.buildBidiText(text, style: effective, textAlign: align);
    }

    /// Label + value on a dotted-style bottom line, like the printed
    /// receipt. Empty values keep the blank line for handwriting.
    pw.Widget fieldLine(String label, String value, {double size = 15}) {
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            label,
            textDirection: pw.TextDirection.rtl,
            style: style(size: size),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Container(
              constraints: const pw.BoxConstraints(minHeight: 24),
              padding: const pw.EdgeInsets.only(bottom: 2),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: _lineGrey, width: 0.7),
                ),
              ),
              child: value.trim().isEmpty
                  ? pw.SizedBox(height: 20)
                  : rtlText(value.trim(), size: size, bold: false),
            ),
          ),
        ],
      );
    }

    pw.Widget amountBox(String label, String value) {
      return pw.Column(
        children: [
          pw.Text(
            label,
            textDirection: pw.TextDirection.rtl,
            style: style(size: 13),
          ),
          pw.SizedBox(height: 3),
          pw.Container(
            width: 70,
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            decoration: pw.BoxDecoration(
              color: _shade,
              border: pw.Border.all(color: PdfHelpers.black, width: 0.8),
            ),
            child: pw.Center(
              child: pw.Text(
                value,
                textDirection: pw.TextDirection.ltr,
                style: style(size: 14),
              ),
            ),
          ),
        ],
      );
    }

    final pounds = AmountInWords.formatMoney(receipt.poundsPart.toDouble());
    final piasters = receipt.piastersPart == 0
        ? '—'
        : receipt.piastersPart.toString().padLeft(2, '0');
    final receiptNumber = AppValidators.normalizeDigits(
      receipt.receiptNumber.trim(),
    );

    // نقدًا / شيك رقم ... على بنك ... بتاريخ ...
    final paymentLabel = receipt.isCheque ? 'شيك رقم :' : 'نقدًا';
    final paymentLine = receipt.isCheque ? receipt.chequeNumber.trim() : '';
    final bankLine = receipt.isCheque ? receipt.bankName.trim() : '';
    final chequeDateLine = receipt.isCheque ? receipt.chequeDate.trim() : '';

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfHelpers.black, width: 1.4),
                ),
                child: pw.Container(
                  padding: const pw.EdgeInsets.fromLTRB(22, 18, 22, 22),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfHelpers.black, width: 0.6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      // Header: title centered, جنيه/قرش boxes on the left
                      // (last in RTL order), as in the printed receipt.
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.SizedBox(width: 148),
                          pw.Expanded(
                            child: pw.Column(
                              children: [
                                pw.Center(
                                  child: PdfHelpers.underlinedRtlText(
                                    'إيصال استلام نقدية',
                                    style: style(size: 20),
                                    textAlign: pw.TextAlign.center,
                                    borderWidth: 1.2,
                                  ),
                                ),
                                pw.SizedBox(height: 8),
                                pw.Center(
                                  child: pw.Row(
                                    mainAxisSize: pw.MainAxisSize.min,
                                    children: [
                                      pw.Text(
                                        'رقم الإيصال:',
                                        textDirection: pw.TextDirection.rtl,
                                        style: style(size: 13),
                                      ),
                                      pw.SizedBox(width: 6),
                                      pw.Text(
                                        receiptNumber.isEmpty
                                            ? '................'
                                            : receiptNumber,
                                        textDirection: pw.TextDirection.ltr,
                                        style: style(
                                          size: 15,
                                        ).copyWith(color: _red),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.Row(
                            children: [
                              amountBox('جنيه', pounds),
                              pw.SizedBox(width: 8),
                              amountBox('قرش', piasters),
                            ],
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 22),

                      fieldLine('استلمنا من السادة :', receipt.receivedFrom),
                      pw.SizedBox(height: 16),

                      // مبلغ وقدره on the shaded band, as printed.
                      pw.Container(
                        color: _shade,
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: pw.Row(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'مبلغ وقدره :',
                              textDirection: pw.TextDirection.rtl,
                              style: style(size: 15),
                            ),
                            pw.SizedBox(width: 8),
                            pw.Expanded(
                              child: rtlText(
                                receipt.amountInWords,
                                size: 15,
                                bold: false,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.SizedBox(height: 16),

                      // نقدًا / شيك رقم ... على بنك ... بتاريخ ...
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Expanded(
                            flex: 3,
                            child: fieldLine(
                              paymentLabel,
                              paymentLine,
                              size: 13,
                            ),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            flex: 2,
                            child: fieldLine('على بنك :', bankLine, size: 13),
                          ),
                          pw.SizedBox(width: 12),
                          pw.Expanded(
                            flex: 3,
                            child: fieldLine(
                              'بتاريخ :',
                              chequeDateLine,
                              size: 13,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 16),

                      fieldLine('وذلك نظير :', receipt.purpose),
                      if (receipt.hasAccountSummary) ...[
                        pw.SizedBox(height: 16),
                        pw.Container(
                          color: _shade,
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                            children: [
                              rtlText(
                                'إجمالي الفاتورة: ${receipt.formattedInvoiceTotal} جنيه',
                                size: 14,
                              ),
                              rtlText(
                                'المسدد الآن: ${receipt.formattedAmount} جنيه',
                                size: 14,
                              ),
                              rtlText(
                                'المتبقي بعد هذا السداد: ${receipt.formattedRemainingAfter} جنيه',
                                size: 14,
                              ),
                            ],
                          ),
                        ),
                      ],
                      pw.SizedBox(height: 34),

                      // تحريرًا في (right) + المستلم والتوقيع (left).
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: fieldLine('تحريرًا في :', receipt.date),
                          ),
                          pw.SizedBox(width: 36),
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                              children: [
                                pw.Center(
                                  child: pw.Text(
                                    'المستلم',
                                    textDirection: pw.TextDirection.rtl,
                                    style: style(size: 15),
                                  ),
                                ),
                                pw.SizedBox(height: 10),
                                fieldLine('الاسم :', receipt.receiverName),
                                pw.SizedBox(height: 22),
                                fieldLine('التوقيع :', ''),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              pw.Spacer(),
            ],
          ),
        ),
      ),
    );

    return doc.save();
  }
}
