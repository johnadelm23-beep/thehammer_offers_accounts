import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/pdf_helpers.dart';

class FirePumpPdfGenerator implements DocumentGenerator<FirePumpRequest> {
  FirePumpPdfGenerator({PdfArialFonts? fonts}) : _injectedFonts = fonts;

  final PdfArialFonts? _injectedFonts;

  /// Original template page size: US Letter (12240 x 15840 dxa = 612 x 792 pt).
  static const PdfPageFormat pageFormat = PdfPageFormat(
    612.0,
    792.0,
    marginTop: 32.4,
    marginBottom: 28.8,
    marginLeft: 36.0,
    marginRight: 36.0,
  );

  // Original Table 1 column widths in visual Left -> Right order (sum = 540.0 pt).
  static const double _colCapacityW = 82.8;
  static const double _colSerialW = 97.2;
  static const double _colCountryW = 72.0;
  static const double _colModelW = 104.4;
  static const double _colBrandW = 104.4;
  static const double _colComponentW = 79.2;

  static const double _thickBorder = 2.0; // w:sz="16" (16/8 pt)
  static const double _thinBorder = 0.75; // w:sz="6" (6/8 pt)

  // Original static Arabic texts preserved verbatim.
  static const String _headerText =
      'السادة معمل اختبار المضخات بالإدارة العامة للحماية المدنية';
  static const String _requestIntroText =
      'برجاء التقدم بعمل اختبار لمجموعة مضخات حريق بالمواصفات الآتية:';
  static const String _projectIntroText =
      'و ذلك لاعتماد المجموعة وتركيبها في المشروع كما موضح بالأسفل:';
  static const String _attachmentsHeadingText = 'مرفق لسيادتكم الآتي :';
  static const String _attachment1 =
      '1- كتالوجات الخاصة بالمجموعة (محرك ومضخة ولوحة تحكم).';
  static const String _attachment2 =
      '2- كتالوجات فنية والرسومات البيانية لقدرة المضخات.';
  static const String _attachment3 =
      '3- المستندات الدالة على بلد المنشأ (الإفراج الجمركي / شهادة المنشأ / الباكنج ليست).';
  static const String _attachment4 =
      '4- تقرير الاستشاري موضحاً به معدلات التصريف والضغوط المطلوبة.';
  static const String _declaration1 =
      'مع الالتزام بتقديم المضخات كما هو موضح بأعلاه وكامل استعدادنا بسداد الرسوم المقررة،';
  static const String _declaration2 =
      'وأن تكون جميع مستلزمات الاختبار جاهزة مع الميعاد المحدد لاستلام المضخات.';
  static const String _closingText = 'وتفضلوا بقبول فائق الاحترام،،،';

  @override
  Future<Uint8List> generatePdf(FirePumpRequest request) async {
    final fonts = _injectedFonts ?? await PdfHelpers.loadArialFonts();

    final doc = pw.Document(
      title: 'طلب اختبار مضخات حريق',
      author: 'THEHAMMER Docs',
    );

    final baseBold = pw.TextStyle(
      font: fonts.bold,
      fontBold: fonts.bold,
      fontNormal: fonts.regular,
      color: PdfHelpers.black,
    );

    final baseRegular = pw.TextStyle(
      font: fonts.regular,
      fontBold: fonts.bold,
      fontNormal: fonts.regular,
      color: PdfHelpers.black,
    );

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        theme: pw.ThemeData.withFont(
          base: fonts.regular,
          bold: fonts.bold,
        ),
        // pw.Row inside Directionality(rtl) automatically lays out children
        // Right -> Left. pw.Table does NOT read Directionality, so Table columns
        // stay in visual Left -> Right order.
        build: (context) => pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // P[0]: Main addressee title (15 pt Bold Underlined Centered)
              pw.Center(
                child: PdfHelpers.underlinedRtlText(
                  _headerText,
                  style: baseBold.copyWith(fontSize: 15.0),
                  textAlign: pw.TextAlign.center,
                  borderWidth: 1.0,
                ),
              ),
              pw.SizedBox(height: 22.0),

              // P[2]: Request intro (14 pt Bold Underlined, aligned right in RTL)
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: PdfHelpers.underlinedRtlText(
                  _requestIntroText,
                  style: baseBold.copyWith(fontSize: 14.0),
                  textAlign: pw.TextAlign.right,
                  borderWidth: 0.9,
                ),
              ),
              pw.SizedBox(height: 8.0),

              // Table 1: 7 rows x 6 columns
              _buildComponentsTable(request, baseBold),
              pw.SizedBox(height: 8.0),

              // P[4]: Project section intro (13 pt Bold Underlined, RTL)
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: PdfHelpers.underlinedRtlText(
                  _projectIntroText,
                  style: baseBold.copyWith(fontSize: 13.0),
                  textAlign: pw.TextAlign.right,
                  borderWidth: 0.85,
                ),
              ),
              pw.SizedBox(height: 6.0),

              // P[5..8]: Project fields (12 pt Bold)
              _buildLabeledFieldLine(
                label: 'اسم المشروع :',
                value: request.projectName,
                emptyDots: '.' * 140,
                style: baseBold.copyWith(fontSize: 12.0),
              ),
              pw.SizedBox(height: 3.5),
              _buildLabeledFieldLine(
                label: 'عنوان المشروع :',
                value: request.projectAddress,
                emptyDots: '.' * 138,
                style: baseBold.copyWith(fontSize: 12.0),
              ),
              pw.SizedBox(height: 3.5),
              _buildLabeledFieldLine(
                label: 'اسم المالك :',
                value: request.ownerName,
                emptyDots: '.' * 142,
                style: baseBold.copyWith(fontSize: 12.0),
              ),
              pw.SizedBox(height: 3.5),
              _buildLabeledFieldLine(
                label: 'الجهة الطالبة :',
                value: request.requestingEntity,
                emptyDots: '.' * 140,
                style: baseBold.copyWith(fontSize: 12.0),
              ),
              pw.SizedBox(height: 3.5),

              // P[9]: Consultant report + Required GPM + Required Bar on one RTL row
              _buildConsultantAndCapacityLine(request, baseBold),
              pw.SizedBox(height: 6.0),

              // P[10]: Attachments heading (12 pt Bold Underlined)
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: PdfHelpers.underlinedRtlText(
                  _attachmentsHeadingText,
                  style: baseBold.copyWith(fontSize: 12.0),
                  textAlign: pw.TextAlign.right,
                  borderWidth: 0.8,
                ),
              ),
              pw.SizedBox(height: 3.5),

              // P[11..14]: Attachments 1-4 (12 pt Regular)
              _buildAttachmentLine(_attachment1, baseRegular),
              pw.SizedBox(height: 2.5),
              _buildAttachmentLine(_attachment2, baseRegular),
              pw.SizedBox(height: 2.5),
              _buildAttachmentLine(_attachment3, baseRegular),
              pw.SizedBox(height: 2.5),
              _buildAttachmentLine(_attachment4, baseRegular),
              pw.SizedBox(height: 6.0),

              // P[15..16]: Declarations (12 pt Bold)
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  _declaration1,
                  textDirection: pw.TextDirection.rtl,
                  textAlign: pw.TextAlign.right,
                  style: baseBold.copyWith(fontSize: 12.0),
                ),
              ),
              pw.SizedBox(height: 2.5),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  _declaration2,
                  textDirection: pw.TextDirection.rtl,
                  textAlign: pw.TextAlign.right,
                  style: baseBold.copyWith(fontSize: 12.0),
                ),
              ),
              pw.SizedBox(height: 16.0),

              // P[18]: Closing (12 pt Bold Centered)
              pw.Center(
                child: pw.Text(
                  _closingText,
                  textDirection: pw.TextDirection.rtl,
                  textAlign: pw.TextAlign.center,
                  style: baseBold.copyWith(fontSize: 12.0),
                ),
              ),
              pw.SizedBox(height: 12.0),

              // Table 2: Applicant & Stamp block (3 rows x 2 borderless columns)
              _buildApplicantAndStampTable(request, baseBold),
            ],
          ),
        ),
      ),
    );

    return doc.save();
  }

  pw.Widget _buildComponentsTable(
    FirePumpRequest request,
    pw.TextStyle baseBold,
  ) {
    final components = request.components;
    assert(components.length == 6);

    final tableRows = <pw.TableRow>[
      pw.TableRow(
        children: [
          _tableCell(
            text: 'القدرة',
            style: baseBold.copyWith(fontSize: 11.0),
            isHeader: true,
            rowIndex: 0,
            colIndex: 0,
          ),
          _tableCell(
            text: 'السيريال',
            style: baseBold.copyWith(fontSize: 11.0),
            isHeader: true,
            rowIndex: 0,
            colIndex: 1,
          ),
          _tableCell(
            text: 'بلد المنشأ',
            style: baseBold.copyWith(fontSize: 11.0),
            isHeader: true,
            rowIndex: 0,
            colIndex: 2,
          ),
          _tableCell(
            text: 'الموديل',
            style: baseBold.copyWith(fontSize: 11.0),
            isHeader: true,
            rowIndex: 0,
            colIndex: 3,
          ),
          _tableCell(
            text: 'اسم الماركة',
            style: baseBold.copyWith(fontSize: 11.0),
            isHeader: true,
            rowIndex: 0,
            colIndex: 4,
          ),
          _tableCell(
            text: '',
            style: baseBold.copyWith(fontSize: 11.0),
            isHeader: true,
            rowIndex: 0,
            colIndex: 5,
          ),
        ],
      ),
      for (var i = 0; i < components.length; i++)
        _buildComponentRow(
          component: components[i],
          rowIndex: i + 1,
          baseBold: baseBold,
        ),
    ];

    return pw.Container(
      width: 540.0,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfHelpers.black, width: _thickBorder),
      ),
      child: pw.Table(
        columnWidths: const {
          0: pw.FixedColumnWidth(_colCapacityW),
          1: pw.FixedColumnWidth(_colSerialW),
          2: pw.FixedColumnWidth(_colCountryW),
          3: pw.FixedColumnWidth(_colModelW),
          4: pw.FixedColumnWidth(_colBrandW),
          5: pw.FixedColumnWidth(_colComponentW),
        },
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
        children: tableRows,
      ),
    );
  }

  pw.TableRow _buildComponentRow({
    required PumpComponent component,
    required int rowIndex,
    required pw.TextStyle baseBold,
  }) {
    final capacityText = component.formattedCapacity(multiline: true);

    return pw.TableRow(
      children: [
        _tableCell(
          text: capacityText,
          style: baseBold.copyWith(
            fontSize: PdfHelpers.adaptiveFontSize(
              text: capacityText,
              baseSize: 11.0,
              minSize: 8.5,
              softThreshold: 14,
              hardThreshold: 28,
            ),
          ),
          rowIndex: rowIndex,
          colIndex: 0,
        ),
        _tableCell(
          text: component.serialNumber.trim(),
          style: baseBold.copyWith(
            fontSize: PdfHelpers.adaptiveFontSize(
              text: component.serialNumber,
              baseSize: 11.0,
              minSize: 8.0,
              softThreshold: 14,
              hardThreshold: 30,
            ),
          ),
          rowIndex: rowIndex,
          colIndex: 1,
        ),
        _tableCell(
          text: component.countryOfOrigin.trim(),
          style: baseBold.copyWith(
            fontSize: PdfHelpers.adaptiveFontSize(
              text: component.countryOfOrigin,
              baseSize: 11.0,
              minSize: 8.5,
              softThreshold: 12,
              hardThreshold: 24,
            ),
          ),
          rowIndex: rowIndex,
          colIndex: 2,
        ),
        _tableCell(
          text: component.model.trim(),
          style: baseBold.copyWith(
            fontSize: PdfHelpers.adaptiveFontSize(
              text: component.model,
              baseSize: 11.0,
              minSize: 8.0,
              softThreshold: 16,
              hardThreshold: 32,
            ),
          ),
          rowIndex: rowIndex,
          colIndex: 3,
        ),
        _tableCell(
          text: component.brand.trim(),
          style: baseBold.copyWith(
            fontSize: PdfHelpers.adaptiveFontSize(
              text: component.brand,
              baseSize: 11.0,
              minSize: 8.0,
              softThreshold: 16,
              hardThreshold: 32,
            ),
          ),
          rowIndex: rowIndex,
          colIndex: 4,
        ),
        _tableCell(
          text: component.type.templateRowLabel,
          style: baseBold.copyWith(fontSize: 11.0),
          rowIndex: rowIndex,
          colIndex: 5,
        ),
      ],
    );
  }

  pw.Widget _tableCell({
    required String text,
    required pw.TextStyle style,
    required int rowIndex,
    required int colIndex,
    bool isHeader = false,
  }) {
    final hasThickBottom = rowIndex == 0 || rowIndex == 3;
    final bottomBorder = rowIndex == 6
        ? pw.BorderSide.none
        : pw.BorderSide(
            color: PdfHelpers.black,
            width: hasThickBottom ? _thickBorder : _thinBorder,
          );
    final leftBorder = colIndex == 0
        ? pw.BorderSide.none
        : const pw.BorderSide(color: PdfHelpers.black, width: _thinBorder);

    final lines = text.isEmpty ? const <String>[] : text.split('\n');

    return pw.Container(
      constraints: const pw.BoxConstraints(minHeight: 21.5),
      padding: const pw.EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.5),
      decoration: pw.BoxDecoration(
        color: isHeader ? PdfHelpers.headerShade : null,
        border: pw.Border(
          left: leftBorder,
          bottom: bottomBorder,
        ),
      ),
      alignment: pw.Alignment.center,
      child: lines.isEmpty
          ? pw.SizedBox.shrink()
          : pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                for (final line in lines)
                  PdfHelpers.buildBidiText(
                    line,
                    style: style,
                    textAlign: pw.TextAlign.center,
                  ),
              ],
            ),
    );
  }

  pw.Widget _buildLabeledFieldLine({
    required String label,
    required String value,
    required String emptyDots,
    required pw.TextStyle style,
  }) {
    final trimmed = value.trim();
    final effectiveSize = PdfHelpers.adaptiveFontSize(
      text: trimmed,
      baseSize: style.fontSize ?? 12.0,
      minSize: 9.5,
      softThreshold: 55,
      hardThreshold: 110,
    );
    final effectiveStyle = style.copyWith(fontSize: effectiveSize);

    // Logical RTL order inside Directionality(rtl): [Label] -> [Value/Dots]
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          textDirection: pw.TextDirection.rtl,
          style: style,
        ),
        pw.SizedBox(width: 6.0),
        pw.Expanded(
          child: trimmed.isEmpty
              ? pw.Text(
                  emptyDots,
                  textDirection: pw.TextDirection.ltr,
                  textAlign: pw.TextAlign.right,
                  maxLines: 1,
                  overflow: pw.TextOverflow.clip,
                  style: style,
                )
              : PdfHelpers.buildBidiText(
                  trimmed,
                  style: effectiveStyle,
                  textAlign: pw.TextAlign.right,
                  maxLines: 2,
                ),
        ),
      ],
    );
  }

  pw.Widget _buildConsultantAndCapacityLine(
    FirePumpRequest request,
    pw.TextStyle baseBold,
  ) {
    final style12 = baseBold.copyWith(fontSize: 12.0);
    final consultant = request.consultantReportInfo.trim();
    final gpm = request.requiredFlowGpm.trim();
    final bar = request.requiredPressureBar.trim();

    // Logical RTL order (Right -> Left):
    // [عن تقرير استشاري :] -> [<consultant>] -> [عند قدرة :] -> [<gpm> GPM] -> [<bar> Bar]
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          'عن تقرير استشاري :',
          textDirection: pw.TextDirection.rtl,
          style: style12,
        ),
        pw.SizedBox(width: 6.0),
        pw.Expanded(
          child: consultant.isEmpty
              ? pw.Text(
                  '.' * 42,
                  textDirection: pw.TextDirection.ltr,
                  textAlign: pw.TextAlign.right,
                  maxLines: 1,
                  overflow: pw.TextOverflow.clip,
                  style: style12,
                )
              : PdfHelpers.buildBidiText(
                  consultant,
                  style: style12.copyWith(
                    fontSize: PdfHelpers.adaptiveFontSize(
                      text: consultant,
                      baseSize: 12.0,
                      minSize: 9.5,
                      softThreshold: 26,
                      hardThreshold: 60,
                    ),
                  ),
                  textAlign: pw.TextAlign.right,
                  maxLines: 2,
                ),
        ),
        pw.SizedBox(width: 12.0),
        pw.Text(
          'عند قدرة :',
          textDirection: pw.TextDirection.rtl,
          style: style12,
        ),
        pw.SizedBox(width: 10.0),
        pw.Text(
          '${gpm.isEmpty ? '..........' : gpm} GPM',
          textDirection: pw.TextDirection.ltr,
          style: style12,
        ),
        pw.SizedBox(width: 14.0),
        pw.Text(
          '${bar.isEmpty ? '..........' : bar} Bar',
          textDirection: pw.TextDirection.ltr,
          style: style12,
        ),
      ],
    );
  }

  pw.Widget _buildAttachmentLine(String text, pw.TextStyle style12Regular) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: PdfHelpers.buildBidiText(
        text,
        style: style12Regular.copyWith(fontSize: 12.0),
        textAlign: pw.TextAlign.right,
      ),
    );
  }

  pw.Widget _buildApplicantAndStampTable(
    FirePumpRequest request,
    pw.TextStyle baseBold,
  ) {
    final applicant = request.applicant;
    final repName = applicant.representativeName.trim();
    final nationalId = applicant.nationalId.trim();
    final phone = applicant.phoneNumber.trim();

    // Logical RTL order (Right -> Left): [Applicant details 270 pt] -> [Stamp 270 pt]
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        // Right half (270 pt): 3 rows of applicant details
        pw.SizedBox(
          width: 270.0,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              // Row 1: مقدمه لسيادتكم : عنه / <name>
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 4.0,
                  vertical: 2.5,
                ),
                child: pw.Row(
                  children: [
                    pw.Text(
                      'مقدمه لسيادتكم :',
                      textDirection: pw.TextDirection.rtl,
                      style: baseBold.copyWith(fontSize: 13.0),
                    ),
                    pw.SizedBox(width: 8.0),
                    pw.Expanded(
                      child: PdfHelpers.buildBidiText(
                        repName.isEmpty ? 'عنه /' : 'عنه / $repName',
                        style: baseBold.copyWith(
                          fontSize: PdfHelpers.adaptiveFontSize(
                            text: repName,
                            baseSize: 11.5,
                            minSize: 9.5,
                            softThreshold: 26,
                            hardThreshold: 48,
                          ),
                        ),
                        textAlign: pw.TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),
              // Row 2: رقم البطاقة : <nationalId>
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 4.0,
                  vertical: 2.5,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: [
                    pw.Text(
                      'رقم البطاقة :',
                      textDirection: pw.TextDirection.rtl,
                      style: baseBold.copyWith(fontSize: 11.5),
                    ),
                    pw.SizedBox(width: 6.0),
                    pw.Text(
                      nationalId,
                      textDirection: pw.TextDirection.ltr,
                      style: baseBold.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
              // Row 3: بيانات التواصل : <phone>
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 4.0,
                  vertical: 2.5,
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: [
                    pw.Text(
                      'بيانات التواصل :',
                      textDirection: pw.TextDirection.rtl,
                      style: baseBold.copyWith(fontSize: 11.5),
                    ),
                    pw.SizedBox(width: 6.0),
                    pw.Text(
                      phone,
                      textDirection: pw.TextDirection.ltr,
                      style: baseBold.copyWith(fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Left half (270 pt): Vertically merged Stamp cell
        pw.SizedBox(
          width: 270.0,
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text(
                'الختم',
                textDirection: pw.TextDirection.rtl,
                textAlign: pw.TextAlign.center,
                style: baseBold.copyWith(fontSize: 15.0),
              ),
              pw.SizedBox(height: 24.0),
              pw.Text(
                '……………….',
                textDirection: pw.TextDirection.ltr,
                textAlign: pw.TextAlign.center,
                style: baseBold.copyWith(fontSize: 13.0),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
