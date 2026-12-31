import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/platform/file_bytes.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/pdf_helpers.dart';

/// Generates the price offer (عرض سعر) PDF matching the company Word
/// template `price_offer_template.docx`: THEHAMMER + IETFS logos, pump
/// photos, OFFER number, project/subject/attn + tel/email/rev fields, a
/// single-item table with automatically calculated total, subtotal in
/// numbers and Arabic words, EXCLUDE TAX, contact footer, red side bar
/// and a faint logo watermark.
class PriceOfferPdfGenerator implements DocumentGenerator<PriceOffer> {
  PriceOfferPdfGenerator({PdfArialFonts? fonts, Map<String, Uint8List>? images})
    : _injectedFonts = fonts,
      _injectedImages = images;

  final PdfArialFonts? _injectedFonts;
  final Map<String, Uint8List>? _injectedImages;

  static const PdfPageFormat pageFormat = PdfPageFormat(
    595.3, // A4, 11906 dxa
    841.9, // 16838 dxa
    marginTop: 21.3, // 425 dxa
    marginBottom: 21.3,
    marginLeft: 24.1, // 482 dxa
    marginRight: 38.0, // template margin + red side bar
  );

  static const _navy = PdfColor.fromInt(0xFF0A2647);
  static const _red = PdfColor.fromInt(0xFFB91C1C);
  static const _barRed = PdfColor.fromInt(0xFFFF0000);
  static const _linkBlue = PdfColor.fromInt(0xFF0563C1);

  static const _imageAssets = {
    'hammerLogo': 'assets/images/price_offer_hammer_logo.png',
    'ietfsLogo': 'assets/images/price_offer_ietfs_logo.png',
    'pump1': 'assets/images/price_offer_pump_set_1.png',
    'pump2': 'assets/images/price_offer_pump_set_2.png',
    'jockey': 'assets/images/price_offer_jockey_pump.png',
    'watermark': 'assets/images/price_offer_watermark.png',
    'iconMail': 'assets/images/price_offer_icon_mail.png',
    'iconPhone': 'assets/images/price_offer_icon_phone.png',
    'iconWeb': 'assets/images/price_offer_icon_web.png',
    'iconLocation': 'assets/images/price_offer_icon_location.png',
  };

  Future<Map<String, pw.MemoryImage>> _loadImages() async {
    final result = <String, pw.MemoryImage>{};
    for (final entry in _imageAssets.entries) {
      try {
        Uint8List? bytes = _injectedImages?[entry.key];
        if (bytes == null) {
          try {
            bytes = (await rootBundle.load(entry.value)).buffer.asUint8List();
          } catch (_) {
            bytes = await readFileBytesIfExists(entry.value);
          }
        }
        if (bytes != null) result[entry.key] = pw.MemoryImage(bytes);
      } catch (_) {
        // A missing decorative image must not block the document.
      }
    }
    return result;
  }

  @override
  Future<Uint8List> generatePdf(PriceOffer offer) async {
    final fonts = _injectedFonts ?? await PdfHelpers.loadArialFonts();
    final en = offer.isEnglish;
    final images = await _loadImages();

    final doc = pw.Document(
      title: AppConstants.priceOfferDocTitle,
      author: 'THEHAMMER Docs',
    );

    pw.TextStyle style({
      double size = 10,
      bool bold = true,
      PdfColor color = PdfHelpers.black,
    }) => pw.TextStyle(
      font: bold ? fonts.bold : fonts.regular,
      fontBold: fonts.bold,
      fontNormal: fonts.regular,
      fontSize: size,
      color: color,
      lineSpacing: 2,
    );

    pw.Widget img(String key, {double? width, double? height}) {
      final image = images[key];
      if (image == null) return pw.SizedBox(width: width, height: height);
      return pw.Image(
        image,
        width: width,
        height: height,
        fit: pw.BoxFit.contain,
      );
    }

    pw.Widget fieldRow(
      String label,
      String value,
      String label2,
      String value2,
    ) {
      pw.Widget cellEn(String l, String v, double labelWidth) => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: labelWidth,
            child: PdfHelpers.buildBidiText(
              l,
              style: style(size: 10),
              textAlign: pw.TextAlign.left,
              forceRtlBase: false,
            ),
          ),
          pw.Expanded(
            child: PdfHelpers.buildBidiText(
              v,
              style: style(size: 10),
              textAlign: pw.TextAlign.left,
              forceRtlBase: false,
            ),
          ),
        ],
      );
      // Arabic: label pinned to the right edge of its column, value
      // immediately to its left, right-aligned next to the label.
      // One RTL text run per field: label, colon and value stay
      // together right-aligned, value immediately after the colon.
      pw.Widget cellAr(String l, String v) => PdfHelpers.buildBidiText(
        v.trim().isEmpty ? l : '$l $v',
        style: style(size: 10),
        textAlign: pw.TextAlign.right,
      );
      return pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 4),
        child: en
            ? pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(flex: 6747, child: cellEn(label, value, 72)),
                  pw.Expanded(flex: 3572, child: cellEn(label2, value2, 52)),
                ],
              )
            : pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(flex: 4300, child: cellAr(label2, value2)),
                  pw.SizedBox(width: 18),
                  pw.Expanded(flex: 6000, child: cellAr(label, value)),
                ],
              ),
      );
    }

    pw.Widget description([String? text]) {
      final lines = (text ?? offer.itemDescription)
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      final children = <pw.Widget>[];
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final isArabic = PdfHelpers.containsArabic(line);
        if (i == 0 && isArabic) {
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: PdfHelpers.buildBidiText(
                line,
                style: style(size: 9.5, color: _red).copyWith(
                  decoration: pw.TextDecoration.underline,
                  decorationColor: _red,
                ),
                textAlign: pw.TextAlign.right,
              ),
            ),
          );
        } else if (i == 0) {
          children.add(
            PdfHelpers.buildBidiText(
              line,
              style: style(size: 10, color: _navy),
              textAlign: pw.TextAlign.left,
              forceRtlBase: false,
            ),
          );
        } else if (isArabic && !line.startsWith('•')) {
          // Arabic heading line, red and underlined as in the template.
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4, bottom: 2),
              child: PdfHelpers.buildBidiText(
                line,
                style: style(size: 9.5, color: _red).copyWith(
                  decoration: pw.TextDecoration.underline,
                  decorationColor: _red,
                ),
                textAlign: pw.TextAlign.right,
              ),
            ),
          );
        } else if (isArabic) {
          children.add(
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 1.5),
              child: PdfHelpers.buildBidiText(
                line,
                style: style(size: 8.5),
                textAlign: pw.TextAlign.right,
              ),
            ),
          );
        } else {
          // English bullet: bold label before the colon, regular rest.
          final colon = line.indexOf(':');
          if (line.startsWith('•') && colon > 0) {
            children.add(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 1.5),
                child: pw.RichText(
                  text: pw.TextSpan(
                    children: [
                      pw.TextSpan(
                        text: '${line.substring(0, colon + 1)} ',
                        style: style(size: 8.5),
                      ),
                      pw.TextSpan(
                        text: line.substring(colon + 1).trim(),
                        style: style(size: 8.5, bold: false),
                      ),
                    ],
                  ),
                ),
              ),
            );
          } else {
            children.add(
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 1.5),
                child: pw.Text(line, style: style(size: 8.5, bold: false)),
              ),
            );
          }
        }
      }
      return pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: children,
      );
    }

    pw.Widget centered(String text, {double size = 10}) => pw.Center(
      child: PdfHelpers.buildBidiText(
        text,
        style: style(size: size),
        textAlign: pw.TextAlign.center,
        forceRtlBase: false,
      ),
    );

    final itemTable = pw.Table(
      border: pw.TableBorder.all(color: PdfHelpers.black, width: 0.8),
      columnWidths: const {
        0: pw.FlexColumnWidth(652),
        1: pw.FlexColumnWidth(6321),
        2: pw.FlexColumnWidth(652),
        3: pw.FlexColumnWidth(595),
        4: pw.FlexColumnWidth(1049),
        5: pw.FlexColumnWidth(1049),
      },
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        pw.TableRow(
          children:
              [
                    centered(en ? 'Item' : 'بند'),
                    centered(en ? 'Description' : 'الوصف'),
                    centered(en ? 'Unit' : 'الوحدة'),
                    centered(en ? 'Qty' : 'الكمية'),
                    centered(en ? 'Unit Price\nEGP' : 'سعر الوحدة\nجنيه'),
                    centered(en ? 'Total\nEGP' : 'الإجمالي\nجنيه'),
                  ]
                  .map(
                    (w) => pw.Padding(
                      padding: const pw.EdgeInsets.all(4),
                      child: w,
                    ),
                  )
                  .toList(),
        ),
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: centered('1', size: 10.5),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(5),
              child: description(),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: centered(
                !en && offer.unit.trim() == 'Set' ? 'طقم' : offer.unit.trim(),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: centered(offer.qty.trim(), size: 10.5),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: centered(offer.formattedUnitPrice),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: centered(offer.formattedTotal),
            ),
          ],
        ),
        if (offer.capacityTestPriceValue > 0)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered('2'),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(5),
                child: PdfHelpers.buildBidiText(
                  en ? 'Pumps test price' : 'سعر اختبار الطلمبات',
                  style: style(size: 9.5),
                  textAlign: en ? pw.TextAlign.left : pw.TextAlign.right,
                  forceRtlBase: !en,
                ),
              ),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered(offer.formattedCapacityTestPrice),
              ),
            ],
          ),
        if (offer.pipesTestPriceValue > 0)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered(offer.capacityTestPriceValue > 0 ? '3' : '2'),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(5),
                child: PdfHelpers.buildBidiText(
                  en ? 'Pipes test price' : 'سعر اختبار مواسير',
                  style: style(size: 9.5),
                  textAlign: en ? pw.TextAlign.left : pw.TextAlign.right,
                  forceRtlBase: !en,
                ),
              ),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered(offer.formattedPipesTestPrice),
              ),
            ],
          ),
        if (offer.faucetTestPriceValue > 0)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered(
                  '${2 + (offer.capacityTestPriceValue > 0 ? 1 : 0) + (offer.pipesTestPriceValue > 0 ? 1 : 0)}',
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(5),
                child: PdfHelpers.buildBidiText(
                  en ? 'Faucet test price' : 'سعر اختبار الحنفية',
                  style: style(size: 9.5),
                  textAlign: en ? pw.TextAlign.left : pw.TextAlign.right,
                  forceRtlBase: !en,
                ),
              ),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered(offer.formattedFaucetTestPrice),
              ),
            ],
          ),
        // Optional extra item (بند إضافي): only rendered when John
        // filled it in; omitted entirely when empty.
        if (offer.extraItem.trim().isNotEmpty)
          pw.TableRow(
            children: [
              pw.Padding(
                padding: const pw.EdgeInsets.all(4),
                child: centered('2', size: 10.5),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(5),
                child: description(offer.extraItem),
              ),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.SizedBox(),
              pw.SizedBox(),
            ],
          ),
      ],
    );

    // Subtotal row as its own aligned table: the label spans the first
    // five template columns (9269 dxa) and the amount the last (1049 dxa).
    // The pdf package has no cell spanning, so two stacked tables with
    // matching column proportions reproduce the merged template row.
    final subtotalTable = pw.Table(
      border: const pw.TableBorder(
        left: pw.BorderSide(color: PdfHelpers.black, width: 0.8),
        right: pw.BorderSide(color: PdfHelpers.black, width: 0.8),
        bottom: pw.BorderSide(color: PdfHelpers.black, width: 0.8),
        verticalInside: pw.BorderSide(color: PdfHelpers.black, width: 0.8),
      ),
      columnWidths: const {
        0: pw.FlexColumnWidth(9269),
        1: pw.FlexColumnWidth(1049),
      },
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.symmetric(
                vertical: 5,
                horizontal: 6,
              ),
              child: pw.Column(
                children: [
                  PdfHelpers.buildBidiText(
                    en
                        ? 'Total Price ( ${offer.subtotalInWordsEnglish} )'
                        : 'إجمالي السعر ( ${offer.subtotalInWords} )',
                    style: style(size: 9.5),
                    textAlign: pw.TextAlign.center,
                    forceRtlBase: !en,
                  ),
                  pw.SizedBox(height: 3),
                  PdfHelpers.buildBidiText(
                    en ? 'EXCLUDE TAX' : 'السعر لا يشمل الضريبة',
                    style: style(size: 9.5),
                    textAlign: pw.TextAlign.center,
                    forceRtlBase: !en,
                  ),
                ],
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(4),
              child: centered(offer.formattedSubtotal),
            ),
          ],
        ),
      ],
    );

    pw.Widget footerCell(
      String icon,
      String text, {
      bool rtl = false,
      double size = 9,
      PdfColor? color,
    }) {
      final label = pw.Expanded(
        child: PdfHelpers.buildBidiText(
          text,
          style: style(size: size, color: color ?? PdfHelpers.black),
          textAlign: rtl ? pw.TextAlign.right : pw.TextAlign.left,
          forceRtlBase: rtl,
        ),
      );
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: rtl
            ? [label, pw.SizedBox(width: 4), img(icon, width: 13, height: 13)]
            : [img(icon, width: 13, height: 13), pw.SizedBox(width: 4), label],
      );
    }

    // Footer emails/websites as real clickable link annotations
    // (mailto: / https://), separated by ' | ' as in the template.
    pw.Widget footerLinksCell(String icon, List<(String, String)> links) {
      final children = <pw.Widget>[];
      for (var i = 0; i < links.length; i++) {
        if (i > 0) {
          children.add(
            pw.Text('  |  ', style: style(size: 9, color: _linkBlue)),
          );
        }
        children.add(
          pw.UrlLink(
            destination: links[i].$2,
            child: pw.Text(
              links[i].$1,
              style: style(size: 9, color: _linkBlue),
            ),
          ),
        );
      }
      return pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          img(icon, width: 13, height: 13),
          pw.SizedBox(width: 4),
          pw.Expanded(
            child: pw.Wrap(
              crossAxisAlignment: pw.WrapCrossAlignment.center,
              children: children,
            ),
          ),
        ],
      );
    }

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
        build: (context) => pw.Stack(
          children: [
            // Red side bar on the right edge, as in the template.
            pw.Positioned(
              right: -30,
              top: -14,
              bottom: -14,
              child: pw.Container(width: 14, color: _barRed),
            ),
            // Faint logo watermark behind the table.
            if (images['watermark'] != null)
              pw.Positioned(
                left: 90,
                top: 330,
                child: pw.Opacity(
                  opacity: 0.13,
                  child: img('watermark', width: 340),
                ),
              ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // Logos + date row
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    img('hammerLogo', width: 118),
                    pw.Expanded(
                      child: pw.Center(
                        child: PdfHelpers.buildBidiText(
                          en
                              ? 'Date: ${offer.date.trim()}'
                              : 'التاريخ: ${offer.date.trim()}',
                          style: style(size: 11),
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                    ),
                    img('ietfsLogo', width: 168),
                  ],
                ),
                pw.SizedBox(height: 6),
                // Pump photos row
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(left: 28),
                      child: img('pump1', width: 96, height: 64),
                    ),
                    img('pump2', width: 96, height: 64),
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(right: 36),
                      child: img('jockey', width: 30, height: 64),
                    ),
                  ],
                ),
                pw.SizedBox(height: 8),
                pw.Center(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.only(bottom: 1.5),
                    decoration: const pw.BoxDecoration(
                      border: pw.Border(
                        bottom: pw.BorderSide(
                          color: PdfHelpers.black,
                          width: 1,
                        ),
                      ),
                    ),
                    child: PdfHelpers.buildBidiText(
                      en
                          ? 'Price Offer No. ${offer.offerNumber.trim()}'
                          : 'عرض سعر رقم ${offer.offerNumber.trim()}',
                      style: style(size: 11.5),
                      textAlign: pw.TextAlign.center,
                    ),
                  ),
                ),
                pw.SizedBox(height: 12),
                fieldRow(
                  en ? 'Project:' : 'المشروع:',
                  offer.project.trim(),
                  en ? 'Phone:' : 'الهاتف:',
                  offer.tel.trim(),
                ),
                fieldRow(
                  en ? 'Subject:' : 'الموضوع:',
                  offer.subject.trim(),
                  en ? 'Email:' : 'البريد الإلكتروني:',
                  offer.email.trim(),
                ),
                fieldRow(
                  en ? 'Attention:' : 'عناية:',
                  offer.attn.trim(),
                  en ? 'Revision:' : 'مراجعة:',
                  offer.rev.trim(),
                ),
                pw.SizedBox(height: 10),
                itemTable,
                subtotalTable,
                pw.Spacer(),
                // Contact footer
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      flex: 4762,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                        children: [
                          footerLinksCell(
                            'iconMail',
                            PriceOffer.footerEmailLinks,
                          ),
                          pw.SizedBox(height: 5),
                          footerCell(
                            'iconPhone',
                            offer.footerPhone.trim(),
                            size: 11.5,
                            color: _red,
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(width: 14),
                    pw.Expanded(
                      flex: 5556,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                        children: [
                          footerLinksCell(
                            'iconWeb',
                            PriceOffer.footerWebsiteLinks,
                          ),
                          pw.SizedBox(height: 5),
                          footerCell(
                            'iconLocation',
                            offer.footerAddress.trim(),
                            rtl: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }
}
