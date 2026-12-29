import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:path/path.dart' as p;
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/utils/arabic_formatters.dart';
import 'package:thehammer_docs/core/widgets/app_card.dart';
import 'package:thehammer_docs/core/widgets/app_section_header.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/authorization_prefill_mapper.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/screens/authorization_form_screen.dart';
import 'package:thehammer_docs/core/widgets/id_image_view.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_pdf_service.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/cash_receipt_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/price_offer_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class DocumentDetailsScreen extends StatefulWidget {
  const DocumentDetailsScreen({super.key, required this.record});

  final DocumentRecord record;

  @override
  State<DocumentDetailsScreen> createState() => _DocumentDetailsScreenState();
}

class _DocumentDetailsScreenState extends State<DocumentDetailsScreen> {
  bool _fileExists = true;
  int _fileSize = 0;
  bool _isRegenerating = false;
  late DocumentRecord _record;

  @override
  void initState() {
    super.initState();
    _record = widget.record;
    _checkFile();
  }

  Future<void> _checkFile() async {
    final fileService = sl<PdfFileService>();
    final exists = await fileService.fileExists(_record.pdfPath);
    final size = exists ? await fileService.pdfFileSize(_record.pdfPath) : 0;
    if (mounted) {
      setState(() {
        _fileExists = exists;
        _fileSize = size;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = _record;
    final request = record.decodeFirePumpRequest();
    final certificate = record.decodeAuthorizationCertificate();
    final offer = record.decodePriceOffer();
    final receipt = record.decodeCashReceipt();
    final fileService = sl<PdfFileService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.documentDetailsTitle),
        actions: [
          IconButton(
            tooltip: AppStrings.delete,
            onPressed: () => _confirmDelete(context, record),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.all(16.w),
        children: [
          if (!_fileExists && !kIsWeb)
            AppCard(
              margin: EdgeInsets.only(bottom: 12.h),
              backgroundColor: AppTheme.errorColor.withValues(alpha: 0.08),
              borderColor: AppTheme.errorColor.withValues(alpha: 0.35),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AppTheme.errorColor,
                  ),
                  SizedBox(width: 8.w),
                  const Expanded(child: Text(AppStrings.fileMissingWarning)),
                ],
              ),
            ),
          const AppSectionHeader(title: AppStrings.sectionProjectInfo),
          SizedBox(height: 10.h),
          AppCard(
            child: Column(
              children: [
                _DetailRow(label: 'نوع المستند', value: record.documentTitle),
                if (certificate != null)
                  _DetailRow(
                    label: 'رقم المشروع',
                    value: certificate.projectNumber,
                  ),
                if (offer != null) ...[
                  _DetailRow(label: 'رقم العرض', value: offer.offerNumber),
                  _DetailRow(label: 'تاريخ العرض', value: offer.date),
                  _DetailRow(label: 'الموضوع', value: offer.subject),
                ],
                if (receipt != null) ...[
                  _DetailRow(
                    label: 'رقم الإيصال',
                    value: receipt.receiptNumber,
                  ),
                  _DetailRow(label: 'تحريرًا في', value: receipt.date),
                ],
                _DetailRow(
                  label: receipt != null ? 'استلمنا من السادة' : 'اسم المشروع',
                  value: record.projectName,
                ),
                if (certificate != null)
                  _DetailRow(
                    label: 'الطلمبات',
                    value: certificate.pumpsDescription,
                  ),
                if (request != null)
                  _DetailRow(
                    label: 'عنوان المشروع',
                    value: request.projectAddress,
                  ),
                _DetailRow(
                  label: record.isAuthorization
                      ? 'المفوَّض'
                      : record.isPriceOffer
                      ? 'عناية'
                      : record.isCashReceipt
                      ? 'المستلم'
                      : 'اسم المالك',
                  value: record.ownerName,
                ),
                if (!record.isPriceOffer && !record.isCashReceipt)
                  _DetailRow(
                    label: record.isAuthorization
                        ? 'الشركة المفوِّضة'
                        : 'الجهة الطالبة',
                    value: record.requestingEntity,
                  ),
                if (certificate != null)
                  _DetailRow(
                    label: 'السجل التجاري',
                    value: certificate.commercialRegister,
                  ),
                if (request != null) ...[
                  _DetailRow(
                    label: 'التقرير الاستشاري',
                    value: request.consultantReportInfo,
                  ),
                  _DetailRow(
                    label: 'القدرة المطلوبة',
                    value: [
                      if (request.requiredFlowGpm.isNotEmpty)
                        '${request.requiredFlowGpm} GPM',
                      if (request.requiredPressureBar.isNotEmpty)
                        '${request.requiredPressureBar} Bar',
                    ].join('  •  '),
                  ),
                ],
                _DetailRow(
                  label: 'تاريخ الإنشاء',
                  value: ArabicFormatters.formatDateTime(record.createdAt),
                ),
                if (_fileExists) ...[
                  _DetailRow(
                    label: 'اسم الملف',
                    value: p.basename(record.pdfPath),
                  ),
                  _DetailRow(
                    label: 'حجم الملف',
                    value: ArabicFormatters.formatFileSize(_fileSize),
                  ),
                ],
              ],
            ),
          ),
          if (request != null) ...[
            SizedBox(height: 16.h),
            const AppSectionHeader(title: AppStrings.sectionPumpsComponents),
            SizedBox(height: 10.h),
            for (final c in request.components)
              AppCard(
                margin: EdgeInsets.only(bottom: 8.h),
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.type.uiLabel,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    _DetailRow(label: AppStrings.brandLabel, value: c.brand),
                    _DetailRow(label: AppStrings.modelLabel, value: c.model),
                    _DetailRow(
                      label: AppStrings.countryLabel,
                      value: c.countryOfOrigin,
                    ),
                    _DetailRow(
                      label: AppStrings.serialLabel,
                      value: c.serialNumber,
                    ),
                    _DetailRow(label: 'القدرة', value: c.formattedCapacity()),
                  ],
                ),
              ),
            SizedBox(height: 10.h),
            const AppSectionHeader(title: AppStrings.sectionApplicantInfo),
            SizedBox(height: 10.h),
            AppCard(
              child: Column(
                children: [
                  _DetailRow(
                    label: AppStrings.representativeLabel,
                    value: request.applicant.representativeName,
                  ),
                  _DetailRow(
                    label: AppStrings.nationalIdLabel,
                    value: request.applicant.nationalId,
                  ),
                  _DetailRow(
                    label: AppStrings.phoneLabel,
                    value: request.applicant.phoneNumber,
                  ),
                ],
              ),
            ),
          ],
          if (offer != null) ...[
            SizedBox(height: 16.h),
            const AppSectionHeader(title: AppStrings.sectionPriceOfferItem),
            SizedBox(height: 10.h),
            AppCard(
              child: Column(
                children: [
                  _DetailRow(
                    label: 'الماركة والبلد',
                    value:
                        '${offer.brand} (${offer.countryOfOrigin}) — ${offer.brandArabic} ${offer.countryOfOriginArabic}',
                  ),
                  _DetailRow(
                    label: 'المواصفات',
                    value:
                        '${offer.capacityGpm} GPM @ ${offer.pressureBar} Bar — كهرباء ${offer.electricMotorHp} HP، ديزل ${offer.dieselEngineHp} HP، جوكي ${offer.jockeyPumpHp} HP',
                  ),
                  _DetailRow(label: 'وصف البند', value: offer.itemDescription),
                  if (offer.extraItem.trim().isNotEmpty)
                    _DetailRow(label: 'بند إضافي', value: offer.extraItem),
                  _DetailRow(label: 'الوحدة', value: offer.unit),
                  _DetailRow(label: 'الكمية', value: offer.qty),
                  _DetailRow(
                    label: 'سعر الوحدة',
                    value: '${offer.formattedUnitPrice} EGP',
                  ),
                  _DetailRow(
                    label: 'الإجمالي',
                    value: '${offer.formattedTotal} EGP',
                  ),
                  _DetailRow(
                    label: 'الإجمالي بالحروف',
                    value: offer.subtotalInWords,
                  ),
                  _DetailRow(label: 'التليفون', value: offer.tel),
                  _DetailRow(label: 'الإيميل', value: offer.email),
                  _DetailRow(label: 'REV', value: offer.rev),
                ],
              ),
            ),
          ],
          if (receipt != null) ...[
            SizedBox(height: 16.h),
            const AppSectionHeader(title: AppStrings.sectionCashReceiptAmount),
            SizedBox(height: 10.h),
            AppCard(
              child: Column(
                children: [
                  _DetailRow(
                    label: 'المبلغ',
                    value: '${receipt.formattedAmount} جنيه',
                  ),
                  _DetailRow(label: 'مبلغ وقدره', value: receipt.amountInWords),
                  _DetailRow(
                    label: 'طريقة الاستلام',
                    value: receipt.isCheque ? 'شيك' : 'نقدًا',
                  ),
                  if (receipt.isCheque) ...[
                    _DetailRow(label: 'شيك رقم', value: receipt.chequeNumber),
                    _DetailRow(label: 'على بنك', value: receipt.bankName),
                    _DetailRow(label: 'بتاريخ', value: receipt.chequeDate),
                  ],
                  _DetailRow(label: 'وذلك نظير', value: receipt.purpose),
                ],
              ),
            ),
          ],
          if (certificate != null) ...[
            SizedBox(height: 16.h),
            const AppSectionHeader(title: AppStrings.sectionAuthorizedPerson),
            SizedBox(height: 10.h),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DetailRow(
                    label: AppStrings.authorizedNameLabel.replaceAll(' *', ''),
                    value: certificate.authorizedPerson.name,
                  ),
                  _DetailRow(
                    label: AppStrings.nationalIdLabel,
                    value: certificate.authorizedPerson.nationalId,
                  ),
                  SizedBox(height: 10.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: AspectRatio(
                      aspectRatio: 617 / 397,
                      child: IdImageView(
                        idImagePath: certificate.authorizedPerson.idImagePath,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 20.h),
          if (certificate != null) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
              ),
              onPressed: () {
                final cloned = certificate.copyWith(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  createdAt: DateTime.now(),
                );
                Navigator.of(
                  context,
                ).pushNamed(AppRouter.authorizationForm, arguments: cloned);
              },
              icon: const Icon(Icons.copy_outlined),
              label: const Text(AppStrings.duplicateAsNew),
            ),
            SizedBox(height: 10.h),
          ],
          if (offer != null) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
              ),
              onPressed: () {
                final cloned = offer.copyWith(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  createdAt: DateTime.now(),
                );
                Navigator.of(
                  context,
                ).pushNamed(AppRouter.priceOfferForm, arguments: cloned);
              },
              icon: const Icon(Icons.copy_outlined),
              label: const Text(AppStrings.duplicateAsNew),
            ),
            SizedBox(height: 10.h),
          ],
          if (receipt != null) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
              ),
              onPressed: () {
                final cloned = receipt.copyWith(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  createdAt: DateTime.now(),
                );
                Navigator.of(
                  context,
                ).pushNamed(AppRouter.cashReceiptForm, arguments: cloned);
              },
              icon: const Icon(Icons.copy_outlined),
              label: const Text(AppStrings.duplicateAsNew),
            ),
            SizedBox(height: 10.h),
          ],
          if (!_fileExists &&
              !kIsWeb &&
              (request != null ||
                  certificate != null ||
                  offer != null ||
                  receipt != null)) ...[
            ElevatedButton.icon(
              onPressed: _isRegenerating ? null : () => _regeneratePdf(context),
              icon: _isRegenerating
                  ? SizedBox(
                      width: 16.w,
                      height: 16.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.refresh_outlined),
              label: const Text(AppStrings.regenerateDocument),
            ),
            SizedBox(height: 10.h),
          ],
          if (request != null) ...[
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
              ),
              onPressed: () {
                Navigator.of(context).pushNamed(
                  AppRouter.authorizationForm,
                  arguments: AuthorizationFormArgs(
                    initialCertificate:
                        AuthorizationPrefillMapper.fromFirePumpRequest(request),
                    loadSettingsDefaults: true,
                  ),
                );
              },
              icon: const Icon(Icons.assignment_ind_outlined),
              label: const Text(AppStrings.createAuthorizationForSameProject),
            ),
            SizedBox(height: 10.h),
            OutlinedButton.icon(
              onPressed: () {
                final cloned = FirePumpRequest(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  projectName: request.projectName,
                  projectAddress: request.projectAddress,
                  ownerName: request.ownerName,
                  requestingEntity: request.requestingEntity,
                  consultantReportInfo: request.consultantReportInfo,
                  requiredFlowGpm: request.requiredFlowGpm,
                  requiredPressureBar: request.requiredPressureBar,
                  components: request.components,
                  applicant: request.applicant,
                );
                Navigator.of(
                  context,
                ).pushNamed(AppRouter.firePumpForm, arguments: cloned);
              },
              icon: const Icon(Icons.copy_outlined),
              label: const Text(AppStrings.duplicateAsNew),
            ),
          ],
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: !_fileExists && !kIsWeb
                      ? null
                      : () async {
                          final pdfService = sl<DocumentPdfService>();
                          final bytes = await pdfService.bytesFor(record);
                          if (bytes == null) return;
                          final res = await fileService.openPdfBytes(
                            bytes: bytes,
                            projectName: pdfService.baseNameFor(record),
                          );
                          if (res.type.name != 'done' && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(AppStrings.errorOpeningFile),
                                backgroundColor: AppTheme.errorColor,
                              ),
                            );
                          }
                        },
                  icon: const Icon(Icons.open_in_new_outlined),
                  label: const Text(AppStrings.openExternal),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: !_fileExists && !kIsWeb
                      ? null
                      : () async {
                          final pdfService = sl<DocumentPdfService>();
                          final bytes = await pdfService.bytesFor(record);
                          if (bytes == null) return;
                          await fileService.sharePdfBytes(
                            bytes: bytes,
                            projectName: pdfService.baseNameFor(record),
                            title: record.projectName,
                          );
                        },
                  icon: const Icon(Icons.share_outlined),
                  label: const Text(AppStrings.share),
                ),
              ),
            ],
          ),
          if (_fileExists || kIsWeb) ...[
            SizedBox(height: 8.h),
            OutlinedButton.icon(
              onPressed: () async {
                final bytes = await sl<DocumentPdfService>().bytesFor(record);
                if (bytes == null) return;
                await fileService.printPdfBytes(
                  bytes: bytes,
                  projectName: record.projectName,
                  pageFormat: record.isAuthorization
                      ? AuthorizationPdfGenerator.pageFormat
                      : record.isPriceOffer
                      ? PriceOfferPdfGenerator.pageFormat
                      : record.isCashReceipt
                      ? CashReceiptPdfGenerator.pageFormat
                      : null,
                );
              },
              icon: const Icon(Icons.print_outlined),
              label: const Text(AppStrings.print),
            ),
          ],
          SizedBox(height: 24.h),
        ],
      ),
    );
  }

  Future<void> _regeneratePdf(BuildContext context) async {
    setState(() => _isRegenerating = true);
    try {
      final fileService = sl<PdfFileService>();
      final record = _record;
      final pdfService = sl<DocumentPdfService>();
      final bytes = await pdfService.regenerateBytes(record);
      if (bytes == null) throw StateError('missing payload');
      final baseName = pdfService.baseNameFor(record);
      final newPath = await fileService.savePdf(
        bytes: bytes,
        projectName: baseName,
      );
      final updated = record.copyWith(pdfPath: newPath);
      await sl<DocumentHistoryRepository>().saveDocument(updated);
      if (!mounted) return;
      setState(() {
        _record = updated;
        _isRegenerating = false;
      });
      await _checkFile();
      sl<HomeCubit>().loadDashboard();
      sl<HistoryCubit>().loadDocuments();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.documentRegeneratedSuccess),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRegenerating = false);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.errorPdfGeneration),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    DocumentRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteConfirmTitle),
        content: const Text(AppStrings.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      final ok = await sl<HistoryCubit>().deleteDocument(record);
      if (ok && context.mounted) {
        sl<HomeCubit>().loadDashboard();
        Navigator.of(context).pop();
      }
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final display = value.trim().isEmpty ? 'غير محدد' : value.trim();
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115.w,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              display,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: value.trim().isEmpty
                    ? AppTheme.textSecondary
                    : AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
