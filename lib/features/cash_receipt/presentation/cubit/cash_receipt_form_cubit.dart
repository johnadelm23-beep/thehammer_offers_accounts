import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/cubit/cash_receipt_form_state.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/cash_receipt_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class CashReceiptFormCubit extends Cubit<CashReceiptFormState> {
  CashReceiptFormCubit({
    required this._pdfGenerator,
    required this._settingsRepository,
    required this._historyRepository,
    required this._fileService,
    CashReceipt? initialReceipt,
  }) : super(
         CashReceiptFormState(
           receipt: initialReceipt ?? CashReceipt(id: _generateId()),
         ),
       );

  final DocumentGenerator<CashReceipt> _pdfGenerator;
  final SettingsRepository _settingsRepository;
  final DocumentHistoryRepository _historyRepository;
  final PdfFileService _fileService;

  static String _generateId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  String get _fileBaseName {
    final from = state.receipt.receivedFrom.trim();
    final number = state.receipt.receiptNumber.trim();
    if (from.isNotEmpty) return 'إيصال استلام نقدية - $from';
    if (number.isNotEmpty) return 'إيصال استلام نقدية $number';
    return 'إيصال استلام نقدية';
  }

  void updateReceipt({
    String? receiptNumber,
    String? receivedFrom,
    String? amount,
    CashReceiptPaymentMethod? paymentMethod,
    String? chequeNumber,
    String? bankName,
    String? chequeDate,
    String? purpose,
    String? date,
    String? receiverName,
  }) {
    emit(
      state.copyWith(
        receipt: state.receipt.copyWith(
          receiptNumber: receiptNumber != null
              ? AppValidators.normalizeDigits(receiptNumber)
              : null,
          receivedFrom: receivedFrom,
          amount: amount != null ? AppValidators.normalizeDigits(amount) : null,
          paymentMethod: paymentMethod,
          chequeNumber: chequeNumber != null
              ? AppValidators.normalizeDigits(chequeNumber)
              : null,
          bankName: bankName,
          chequeDate: chequeDate,
          purpose: purpose,
          date: date,
          receiverName: receiverName,
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  /// Received-from, a positive amount, purpose and receiver are
  /// required. Cheque details are required only for cheque payment.
  /// The amount in words is generated automatically from the amount.
  String? validateReceipt() {
    final r = state.receipt;
    final fromErr = AppValidators.requiredField(
      r.receivedFrom,
      'استلمنا من السادة',
    );
    if (fromErr != null) return fromErr;
    if (r.amount.trim().isEmpty) return 'حقل "المبلغ" مطلوب';
    final amountErr = AppValidators.optionalPositiveNumber(
      r.amount.replaceAll(',', ''),
      fieldLabel: 'المبلغ',
    );
    if (amountErr != null) return amountErr;
    if (r.isCheque) {
      final chequeErr = AppValidators.requiredField(
        r.chequeNumber,
        'رقم الشيك',
      );
      if (chequeErr != null) return chequeErr;
      final bankErr = AppValidators.requiredField(r.bankName, 'البنك');
      if (bankErr != null) return bankErr;
    }
    final purposeErr = AppValidators.requiredField(r.purpose, 'وذلك نظير');
    if (purposeErr != null) return purposeErr;
    final receiverErr = AppValidators.requiredField(r.receiverName, 'المستلم');
    if (receiverErr != null) return receiverErr;
    return null;
  }

  Future<bool> generatePreviewPdf() async {
    final issue = validateReceipt();
    if (issue != null) {
      emit(
        state.copyWith(
          status: CashReceiptFormStatus.error,
          errorMessage: issue,
        ),
      );
      return false;
    }
    emit(
      state.copyWith(
        status: CashReceiptFormStatus.generating,
        errorMessage: null,
      ),
    );
    try {
      final bytes = await _pdfGenerator.generatePdf(state.receipt);
      emit(
        state.copyWith(
          status: CashReceiptFormStatus.previewReady,
          generatedPdfBytes: bytes,
        ),
      );
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          status: CashReceiptFormStatus.error,
          errorMessage: AppStrings.errorPdfGeneration,
        ),
      );
      return false;
    }
  }

  Future<DocumentRecord?> saveGeneratedDocument() async {
    final bytes = state.generatedPdfBytes;
    if (bytes == null) return null;
    if (state.isSaved) {
      return _historyRepository.getById(state.savedRecordId!);
    }
    emit(state.copyWith(isSaving: true, errorMessage: null));
    try {
      final now = DateTime.now();
      final docId = _generateId();
      final receiptToSave = state.receipt.copyWith(id: docId, createdAt: now);
      final pdfPath = await _fileService.savePdf(
        bytes: bytes,
        projectName: _fileBaseName,
      );
      final record = DocumentRecord(
        id: docId,
        documentType: AppConstants.cashReceiptDocType,
        // Stored in project/owner/requesting columns so history search
        // and cards work for every document type without a schema
        // change: received-from is the searchable name, the receiver
        // is the owner column, amount/number the requesting column.
        projectName: receiptToSave.receivedFrom.trim(),
        ownerName: receiptToSave.receiverName.trim(),
        requestingEntity: receiptToSave.receiptNumber.trim().isEmpty
            ? '${receiptToSave.formattedAmount} جنيه'
            : 'إيصال رقم ${receiptToSave.receiptNumber.trim()} — '
                  '${receiptToSave.formattedAmount} جنيه',
        createdAt: now,
        pdfPath: pdfPath,
        payloadJson: jsonEncode(receiptToSave.toJson()),
      );
      await _historyRepository.saveDocument(record);
      emit(
        state.copyWith(
          receipt: receiptToSave,
          isSaving: false,
          savedRecordId: docId,
          savedPdfPath: pdfPath,
        ),
      );
      return record;
    } catch (_) {
      emit(
        state.copyWith(
          isSaving: false,
          errorMessage: AppStrings.errorSavingFile,
        ),
      );
      return null;
    }
  }

  Future<bool> sharePdf() async {
    final bytes = state.generatedPdfBytes;
    if (bytes == null) return false;
    try {
      final settings = await _settingsRepository.loadSettings();
      if (settings.autoSaveOnExport && !state.isSaved) {
        await saveGeneratedDocument();
      }
      if (state.savedPdfPath != null &&
          await _fileService.fileExists(state.savedPdfPath!)) {
        await _fileService.sharePdfFile(
          filePath: state.savedPdfPath!,
          title: _fileBaseName,
        );
      } else {
        await _fileService.sharePdfBytes(
          bytes: bytes,
          projectName: _fileBaseName,
          title: _fileBaseName,
        );
      }
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.errorSharingFile));
      return false;
    }
  }

  Future<bool> printPdf() async {
    final bytes = state.generatedPdfBytes;
    if (bytes == null) return false;
    try {
      final settings = await _settingsRepository.loadSettings();
      if (settings.autoSaveOnExport && !state.isSaved) {
        await saveGeneratedDocument();
      }
      await _fileService.printPdfBytes(
        bytes: bytes,
        projectName: _fileBaseName,
        pageFormat: CashReceiptPdfGenerator.pageFormat,
      );
      return true;
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.errorPrintingFile));
      return false;
    }
  }

  Future<String?> openPdfExternally() async {
    final bytes = state.generatedPdfBytes;
    if (bytes == null) return AppStrings.errorPdfGeneration;
    try {
      String path;
      if (state.savedPdfPath != null &&
          await _fileService.fileExists(state.savedPdfPath!)) {
        path = state.savedPdfPath!;
      } else {
        path = await _fileService.writeTemporaryPdf(
          bytes: bytes,
          projectName: _fileBaseName,
        );
      }
      final result = await _fileService.openPdfFile(path);
      if (result.type.name != 'done') return AppStrings.errorOpeningFile;
      return null;
    } catch (_) {
      return AppStrings.errorOpeningFile;
    }
  }
}
