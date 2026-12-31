import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_state.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/price_offer_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class PriceOfferFormCubit extends Cubit<PriceOfferFormState> {
  PriceOfferFormCubit({
    required this._pdfGenerator,
    required this._settingsRepository,
    required this._historyRepository,
    required this._fileService,
    PriceOffer? initialOffer,
  }) : super(
         PriceOfferFormState(
           offer: initialOffer ?? PriceOffer(id: _generateId()),
         ),
       );

  final DocumentGenerator<PriceOffer> _pdfGenerator;
  final SettingsRepository _settingsRepository;
  final DocumentHistoryRepository _historyRepository;
  final PdfFileService _fileService;

  static String _generateId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  String get _fileBaseName {
    final project = state.offer.project.trim();
    final number = state.offer.offerNumber.trim();
    if (project.isNotEmpty) return 'عرض سعر - $project';
    if (number.isNotEmpty) return 'عرض سعر $number';
    return 'عرض سعر';
  }

  /// Next offer number: highest numeric offer number among saved
  /// price offers in history, plus one ('1' when none saved yet).
  Future<String> nextOfferNumber() async {
    var maxNumber = 0;
    final records = await _historyRepository.getDocuments();
    for (final record in records) {
      if (record.documentType != AppConstants.priceOfferDocType) continue;
      final saved = record.decodePriceOffer();
      final raw = AppValidators.normalizeDigits(
        (saved?.offerNumber ?? '').trim(),
      );
      final match = RegExp(r'(\d+)\s*$').firstMatch(raw);
      final value = match == null ? null : int.tryParse(match.group(1)!);
      if (value != null && value > maxNumber) maxNumber = value;
    }
    return '${maxNumber + 1}';
  }

  /// Loads footer contact defaults from settings for a fresh offer and
  /// prefills the auto-incremented offer number (still editable).
  Future<void> initializeDefaults({bool forceApply = false}) async {
    try {
      final settings = await _settingsRepository.loadSettings();
      final offer = state.offer;
      final untouched =
          offer.footerPhone == PriceOffer.defaultFooterPhone &&
          offer.footerAddress == PriceOffer.defaultFooterAddress;
      final nextNumber = offer.offerNumber.trim().isEmpty
          ? await nextOfferNumber()
          : offer.offerNumber;
      if (forceApply || untouched || nextNumber != offer.offerNumber) {
        emit(
          state.copyWith(
            offer: offer.copyWith(
              footerPhone: (forceApply || untouched)
                  ? settings.priceOfferFooterPhone
                  : offer.footerPhone,
              footerAddress: (forceApply || untouched)
                  ? settings.priceOfferFooterAddress
                  : offer.footerAddress,
              offerNumber: nextNumber,
            ),
            clearSavedState: true,
            errorMessage: null,
          ),
        );
      }
    } catch (_) {
      // Keep template defaults silently if settings load fails.
    }
  }

  void updateOffer({
    String? date,
    String? offerNumber,
    String? project,
    String? subject,
    String? attn,
    String? tel,
    String? email,
    String? rev,
    String? capacityGpm,
    String? pressureBar,
    String? electricMotorHp,
    String? dieselEngineHp,
    String? jockeyPumpHp,
    String? brand,
    String? brandArabic,
    String? countryOfOrigin,
    String? countryOfOriginArabic,
    String? itemDescription,
    String? extraItem,
    String? unit,
    String? qty,
    String? unitPrice,
    String? capacityTestPrice,
    String? pipesTestPrice,
    String? faucetTestPrice,
    String? language,
  }) {
    String? spec(String? value) =>
        value != null ? AppValidators.normalizeDigits(value) : null;
    var offer = state.offer.copyWith(
      date: date,
      offerNumber: offerNumber,
      project: project,
      subject: subject,
      attn: attn,
      tel: tel != null ? AppValidators.normalizeDigits(tel) : null,
      email: email,
      rev: rev,
      capacityGpm: spec(capacityGpm),
      pressureBar: spec(pressureBar),
      electricMotorHp: spec(electricMotorHp),
      dieselEngineHp: spec(dieselEngineHp),
      jockeyPumpHp: spec(jockeyPumpHp),
      brand: brand,
      brandArabic: brandArabic,
      countryOfOrigin: countryOfOrigin,
      countryOfOriginArabic: countryOfOriginArabic,
      itemDescription: itemDescription,
      extraItem: extraItem,
      unit: unit,
      qty: qty != null ? AppValidators.normalizeDigits(qty) : null,
      unitPrice: unitPrice != null
          ? AppValidators.normalizeDigits(unitPrice)
          : null,
      capacityTestPrice: capacityTestPrice != null
          ? AppValidators.normalizeDigits(capacityTestPrice)
          : null,
      pipesTestPrice: pipesTestPrice != null
          ? AppValidators.normalizeDigits(pipesTestPrice)
          : null,
      faucetTestPrice: faucetTestPrice != null
          ? AppValidators.normalizeDigits(faucetTestPrice)
          : null,
      language: language,
    );
    final languageChanged =
        language != null && language != state.offer.language;
    final specsChanged =
        capacityGpm != null ||
        pressureBar != null ||
        electricMotorHp != null ||
        dieselEngineHp != null ||
        jockeyPumpHp != null;
    // Brand/country edits regenerate the description exactly like spec
    // edits, so the brand and country update in every English and
    // Arabic line at once (and later spec edits keep the chosen brand).
    final brandChanged =
        brand != null ||
        brandArabic != null ||
        countryOfOrigin != null ||
        countryOfOriginArabic != null;
    // Two-way sync: a manual subject edit carrying a capacity/pressure
    // pattern (e.g. "1000 GPM @ 10 BAR") drives the spec fields, and the
    // description is regenerated below. The subject text itself is kept
    // exactly as typed. Explicit spec values in the same call win over
    // the parsed ones. A subject without the pattern leaves specs as-is.
    var subjectSpecsChanged = false;
    if (subject != null && capacityGpm == null && pressureBar == null) {
      final parsed = PriceOffer.parseSubjectSpecs(subject);
      if (parsed != null &&
          (PriceOffer.formatSpecValue(offer.capacityGpm) !=
                  parsed.capacityGpm ||
              PriceOffer.formatSpecValue(offer.pressureBar) !=
                  parsed.pressureBar)) {
        offer = offer.copyWith(
          capacityGpm: parsed.capacityGpm,
          pressureBar: parsed.pressureBar,
        );
        subjectSpecsChanged = true;
      }
    }
    if ((specsChanged ||
            subjectSpecsChanged ||
            brandChanged ||
            languageChanged) &&
        _specsAreValid(offer) &&
        offer.brand.trim().isNotEmpty &&
        offer.countryOfOrigin.trim().isNotEmpty) {
      // Regenerate the description from the specs. Manual description
      // edits stay in place until a spec field (or the subject pattern)
      // changes again, at which point the description is regenerated
      // (stated in the form UI). On a spec-field change the numbers
      // inside the subject are rewritten in place, preserving its
      // wording; a subject without the pattern is left untouched. On a
      // subject-driven change the typed subject is kept verbatim, which
      // also avoids any feedback loop.
      offer = offer.copyWith(
        itemDescription: PriceOffer.generatedItemDescription(
          capacityGpm: offer.capacityGpm,
          pressureBar: offer.pressureBar,
          electricMotorHp: offer.electricMotorHp,
          dieselEngineHp: offer.dieselEngineHp,
          jockeyPumpHp: offer.jockeyPumpHp,
          brand: offer.brand,
          brandArabic: offer.brandArabic,
          countryOfOrigin: offer.countryOfOrigin,
          countryOfOriginArabic: offer.countryOfOriginArabic,
          language: offer.language,
        ),
        subject: languageChanged && PriceOffer.isGeneratedSubject(offer.subject)
            ? PriceOffer.generatedSubject(
                capacityGpm: offer.capacityGpm,
                pressureBar: offer.pressureBar,
                language: offer.language,
              )
            : specsChanged
            ? PriceOffer.replaceSubjectSpecs(
                offer.subject,
                capacityGpm: offer.capacityGpm,
                pressureBar: offer.pressureBar,
              )
            : offer.subject,
      );
    }
    emit(
      state.copyWith(offer: offer, clearSavedState: true, errorMessage: null),
    );
  }

  static bool _isPositiveSpec(String value) {
    final parsed = double.tryParse(AppValidators.normalizeDigits(value.trim()));
    return parsed != null && parsed > 0;
  }

  static bool _specsAreValid(PriceOffer o) =>
      _isPositiveSpec(o.capacityGpm) &&
      _isPositiveSpec(o.pressureBar) &&
      _isPositiveSpec(o.electricMotorHp) &&
      _isPositiveSpec(o.dieselEngineHp) &&
      _isPositiveSpec(o.jockeyPumpHp);

  /// Project, subject, description, unit, a positive qty and a unit price
  /// are required; the rest may stay blank as in the Word template. The
  /// pump-set specs must be positive numbers since they generate the
  /// description and subject.
  String? validateOffer() {
    final o = state.offer;
    final projectErr = AppValidators.requiredField(o.project, 'المشروع');
    if (projectErr != null) return projectErr;
    final subjectErr = AppValidators.requiredField(o.subject, 'الموضوع');
    if (subjectErr != null) return subjectErr;
    final descErr = AppValidators.requiredField(o.itemDescription, 'وصف البند');
    if (descErr != null) return descErr;
    final brandErr = AppValidators.requiredField(o.brand, 'الماركة');
    if (brandErr != null) return brandErr;
    final countryErr = AppValidators.requiredField(
      o.countryOfOrigin,
      'بلد المنشأ',
    );
    if (countryErr != null) return countryErr;
    for (final (value, label) in [
      (o.capacityGpm, 'القدرة (GPM)'),
      (o.pressureBar, 'الضغط (Bar)'),
      (o.electricMotorHp, 'قدرة المحرك الكهرباء (HP)'),
      (o.dieselEngineHp, 'قدرة محرك الديزل (HP)'),
      (o.jockeyPumpHp, 'قدرة الجوكي (HP)'),
    ]) {
      if (value.trim().isEmpty) return 'حقل "$label" مطلوب';
      final err = AppValidators.optionalPositiveNumber(
        value,
        fieldLabel: label,
      );
      if (err != null) return err;
    }
    final unitErr = AppValidators.requiredField(o.unit, 'الوحدة');
    if (unitErr != null) return unitErr;
    if (o.qty.trim().isEmpty) return 'حقل "الكمية" مطلوب';
    final qtyErr = AppValidators.optionalPositiveNumber(
      o.qty,
      fieldLabel: 'الكمية',
    );
    if (qtyErr != null) return qtyErr;
    if (o.unitPrice.trim().isEmpty) return 'حقل "سعر الوحدة" مطلوب';
    final priceErr = AppValidators.optionalPositiveNumber(
      o.unitPrice.replaceAll(',', ''),
      fieldLabel: 'سعر الوحدة',
      allowZero: true,
    );
    if (priceErr != null) return priceErr;
    return null;
  }

  Future<bool> generatePreviewPdf() async {
    final issue = validateOffer();
    if (issue != null) {
      emit(
        state.copyWith(status: PriceOfferFormStatus.error, errorMessage: issue),
      );
      return false;
    }
    emit(
      state.copyWith(
        status: PriceOfferFormStatus.generating,
        errorMessage: null,
      ),
    );
    try {
      final bytes = await _pdfGenerator.generatePdf(state.offer);
      emit(
        state.copyWith(
          status: PriceOfferFormStatus.previewReady,
          generatedPdfBytes: bytes,
        ),
      );
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          status: PriceOfferFormStatus.error,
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
      final offerToSave = state.offer.copyWith(id: docId, createdAt: now);
      final pdfPath = await _fileService.savePdf(
        bytes: bytes,
        projectName: _fileBaseName,
      );
      final record = DocumentRecord(
        id: docId,
        documentType: AppConstants.priceOfferDocType,
        projectName: offerToSave.project.trim(),
        // Stored in owner/requesting columns so history search and cards
        // work for every document type without a schema change.
        ownerName: offerToSave.attn.trim(),
        requestingEntity: offerToSave.offerNumber.trim().isEmpty
            ? offerToSave.subject.trim()
            : 'عرض رقم ${offerToSave.offerNumber.trim()}',
        createdAt: now,
        pdfPath: pdfPath,
        payloadJson: jsonEncode(offerToSave.toJson()),
      );
      await _historyRepository.saveDocument(record);
      emit(
        state.copyWith(
          offer: offerToSave,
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
        pageFormat: PriceOfferPdfGenerator.pageFormat,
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
