import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_state.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class FirePumpFormCubit extends Cubit<FirePumpFormState> {
  FirePumpFormCubit({
    required this._pdfGenerator,
    required this._settingsRepository,
    required this._historyRepository,
    required this._fileService,
    FirePumpRequest? initialRequest,
  }) : super(
          FirePumpFormState(
            request: initialRequest ?? FirePumpRequest(id: _generateId()),
          ),
        );

  final DocumentGenerator<FirePumpRequest> _pdfGenerator;
  final SettingsRepository _settingsRepository;
  final DocumentHistoryRepository _historyRepository;
  final PdfFileService _fileService;

  static String _generateId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> initializeDefaults({bool forceApplyApplicant = false}) async {
    try {
      final settings = await _settingsRepository.loadSettings();
      if (forceApplyApplicant ||
          state.request.applicant == ApplicantInfo.initialDefaults) {
        emit(
          state.copyWith(
            request: state.request.copyWith(
              applicant: settings.defaultApplicant,
            ),
          ),
        );
      }
    } catch (_) {
      // Keep initial defaults silently if settings load fails.
    }
  }

  void setSection(int index) {
    if (index < 0 || index > 2) return;
    emit(state.copyWith(currentSectionIndex: index, errorMessage: null));
  }

  void updateProjectInfo({
    String? projectName,
    String? projectAddress,
    String? ownerName,
    String? requestingEntity,
    String? consultantReportInfo,
    String? requiredFlowGpm,
    String? requiredPressureBar,
  }) {
    emit(
      state.copyWith(
        request: state.request.copyWith(
          projectName: projectName,
          projectAddress: projectAddress,
          ownerName: ownerName,
          requestingEntity: requestingEntity,
          consultantReportInfo: consultantReportInfo,
          requiredFlowGpm: requiredFlowGpm != null
              ? AppValidators.normalizeDigits(requiredFlowGpm)
              : null,
          requiredPressureBar: requiredPressureBar != null
              ? AppValidators.normalizeDigits(requiredPressureBar)
              : null,
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  void updateComponent(int index, PumpComponent updated) {
    if (index < 0 || index >= state.request.components.length) return;
    final list = List<PumpComponent>.from(state.request.components);
    list[index] = updated.copyWith(
      flowRateGpm: AppValidators.normalizeDigits(updated.flowRateGpm),
      pressureBar: AppValidators.normalizeDigits(updated.pressureBar),
      powerHp: AppValidators.normalizeDigits(updated.powerHp),
    );
    emit(
      state.copyWith(
        request: state.request.copyWith(components: list),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  void updateApplicantInfo({
    String? representativeName,
    String? nationalId,
    String? phoneNumber,
  }) {
    emit(
      state.copyWith(
        request: state.request.copyWith(
          applicant: state.request.applicant.copyWith(
            representativeName: representativeName,
            nationalId: nationalId != null
                ? AppValidators.normalizeDigits(nationalId)
                : null,
            phoneNumber: phoneNumber != null
                ? AppValidators.normalizeDigits(phoneNumber)
                : null,
          ),
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  Future<void> restoreApplicantDefaultsFromSettings() async {
    await initializeDefaults(forceApplyApplicant: true);
  }

  /// Validates all sections and returns the first offending section index (0, 1, 2)
  /// along with its Arabic error message, or `null` if valid.
  ({int sectionIndex, String message})? validateRequest() {
    final r = state.request;

    final nameErr = AppValidators.requiredField(r.projectName, 'اسم المشروع');
    if (nameErr != null) return (sectionIndex: 0, message: nameErr);

    final addrErr =
        AppValidators.requiredField(r.projectAddress, 'عنوان المشروع');
    if (addrErr != null) return (sectionIndex: 0, message: addrErr);

    final reqGpmErr = AppValidators.optionalPositiveNumber(
      r.requiredFlowGpm,
      fieldLabel: AppStrings.requiredFlowGpmLabel,
    );
    if (reqGpmErr != null) return (sectionIndex: 0, message: reqGpmErr);

    final reqBarErr = AppValidators.optionalPositiveNumber(
      r.requiredPressureBar,
      fieldLabel: AppStrings.requiredPressureBarLabel,
    );
    if (reqBarErr != null) return (sectionIndex: 0, message: reqBarErr);

    for (final c in r.components) {
      if (c.type.isPump) {
        final gpmErr = AppValidators.optionalPositiveNumber(
          c.flowRateGpm,
          fieldLabel: '${c.type.uiLabel} - ${AppStrings.capacityGpmLabel}',
        );
        if (gpmErr != null) return (sectionIndex: 1, message: gpmErr);

        final barErr = AppValidators.optionalPositiveNumber(
          c.pressureBar,
          fieldLabel: '${c.type.uiLabel} - ${AppStrings.capacityBarLabel}',
        );
        if (barErr != null) return (sectionIndex: 1, message: barErr);
      } else if (c.type.isMotorOrEngine) {
        final hpErr = AppValidators.optionalPositiveNumber(
          c.powerHp,
          fieldLabel: '${c.type.uiLabel} - ${AppStrings.capacityHpLabel}',
        );
        if (hpErr != null) return (sectionIndex: 1, message: hpErr);
      }
    }

    final idErr = AppValidators.optionalNationalId(r.applicant.nationalId);
    if (idErr != null) return (sectionIndex: 2, message: idErr);

    final phoneErr = AppValidators.optionalPhoneNumber(r.applicant.phoneNumber);
    if (phoneErr != null) return (sectionIndex: 2, message: phoneErr);

    return null;
  }

  Future<bool> generatePreviewPdf() async {
    final issue = validateRequest();
    if (issue != null) {
      emit(
        state.copyWith(
          currentSectionIndex: issue.sectionIndex,
          status: FirePumpFormStatus.error,
          errorMessage: issue.message,
        ),
      );
      return false;
    }

    emit(state.copyWith(status: FirePumpFormStatus.generating, errorMessage: null));
    try {
      final bytes = await _pdfGenerator.generatePdf(state.request);
      emit(
        state.copyWith(
          status: FirePumpFormStatus.previewReady,
          generatedPdfBytes: bytes,
        ),
      );
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          status: FirePumpFormStatus.error,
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
      final requestToSave = state.request.copyWith(
        id: docId,
        createdAt: now,
      );

      final pdfPath = await _fileService.savePdf(
        bytes: bytes,
        projectName: requestToSave.projectName,
      );

      final record = DocumentRecord(
        id: docId,
        documentType: AppConstants.firePumpDocType,
        projectName: requestToSave.projectName.trim(),
        ownerName: requestToSave.ownerName.trim(),
        requestingEntity: requestToSave.requestingEntity.trim(),
        createdAt: now,
        pdfPath: pdfPath,
        payloadJson: jsonEncode(requestToSave.toJson()),
      );

      await _historyRepository.saveDocument(record);

      emit(
        state.copyWith(
          request: requestToSave,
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
          title: state.request.projectName,
        );
      } else {
        await _fileService.sharePdfBytes(
          bytes: bytes,
          projectName: state.request.projectName,
          title: state.request.projectName,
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
        projectName: state.request.projectName,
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
          projectName: state.request.projectName,
        );
      }
      final result = await _fileService.openPdfFile(path);
      if (result.type.name != 'done') {
        return result.message.isNotEmpty
            ? AppStrings.errorOpeningFile
            : AppStrings.errorOpeningFile;
      }
      return null;
    } catch (_) {
      return AppStrings.errorOpeningFile;
    }
  }
}
