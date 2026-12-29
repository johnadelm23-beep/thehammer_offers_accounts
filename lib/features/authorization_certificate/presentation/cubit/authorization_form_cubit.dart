import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_state.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class AuthorizationFormCubit extends Cubit<AuthorizationFormState> {
  AuthorizationFormCubit({
    required this._pdfGenerator,
    required this._settingsRepository,
    required this._historyRepository,
    required this._fileService,
    AuthorizationCertificate? initialCertificate,
  }) : super(
         AuthorizationFormState(
           certificate:
               initialCertificate ??
               AuthorizationCertificate(id: _generateId()),
         ),
       );

  final DocumentGenerator<AuthorizationCertificate> _pdfGenerator;
  final SettingsRepository _settingsRepository;
  final DocumentHistoryRepository _historyRepository;
  final PdfFileService _fileService;

  static String _generateId() =>
      DateTime.now().microsecondsSinceEpoch.toString();

  String get _fileBaseName =>
      'تفويض استلام شهادة - ${state.certificate.projectName.trim()}';

  /// Loads the authorized-person/company defaults from settings, unless the
  /// user already edited them (or [forceApply] is set from the
  /// "restore defaults" action).
  Future<void> initializeDefaults({bool forceApply = false}) async {
    try {
      final settings = await _settingsRepository.loadSettings();
      final cert = state.certificate;
      final untouched =
          cert.authorizedPerson == AuthorizedPersonInfo.initialDefaults &&
          cert.companyName == AuthorizationCertificate.defaultCompanyName &&
          cert.commercialRegister ==
              AuthorizationCertificate.defaultCommercialRegister;
      if (forceApply || untouched) {
        emit(
          state.copyWith(
            certificate: cert.copyWith(
              authorizedPerson: settings.effectiveAuthorizedPerson,
              companyName: settings.authorizationCompanyName,
              commercialRegister: settings.authorizationCommercialRegister,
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

  Future<void> restoreDefaultsFromSettings() =>
      initializeDefaults(forceApply: true);

  void updateProjectInfo({
    String? projectNumber,
    String? projectName,
    String? pumpsDescription,
  }) {
    emit(
      state.copyWith(
        certificate: state.certificate.copyWith(
          projectNumber: projectNumber != null
              ? AppValidators.normalizeDigits(projectNumber)
              : null,
          projectName: projectName,
          pumpsDescription: pumpsDescription,
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  void updateAuthorizedPerson({String? name, String? nationalId}) {
    emit(
      state.copyWith(
        certificate: state.certificate.copyWith(
          authorizedPerson: state.certificate.authorizedPerson.copyWith(
            name: name,
            nationalId: nationalId != null
                ? AppValidators.normalizeDigits(nationalId)
                : null,
          ),
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  void updateCompanyInfo({String? companyName, String? commercialRegister}) {
    emit(
      state.copyWith(
        certificate: state.certificate.copyWith(
          companyName: companyName,
          commercialRegister: commercialRegister != null
              ? AppValidators.normalizeDigits(commercialRegister)
              : null,
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  /// Copies a gallery-picked ID-card image into app storage and uses it for
  /// this document only.
  Future<void> setIdImageFromPath(String sourcePath) async {
    try {
      final storedPath = await _fileService.copyIdImage(
        sourcePath: sourcePath,
        prefix: 'form_',
      );
      emit(
        state.copyWith(
          certificate: state.certificate.copyWith(
            authorizedPerson: state.certificate.authorizedPerson.copyWith(
              idImagePath: storedPath,
            ),
          ),
          clearSavedState: true,
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: AppStrings.errorPickingImage));
    }
  }

  void resetIdImageToDefault() {
    emit(
      state.copyWith(
        certificate: state.certificate.copyWith(
          authorizedPerson: state.certificate.authorizedPerson.copyWith(
            idImagePath: '',
          ),
        ),
        clearSavedState: true,
        errorMessage: null,
      ),
    );
  }

  /// Returns the first Arabic validation error, or `null` when valid.
  /// Project number is optional; project name, pumps description, authorized
  /// name, a 14-digit national ID, and company name are required.
  String? validateCertificate() {
    final c = state.certificate;

    final nameErr = AppValidators.requiredField(c.projectName, 'اسم المشروع');
    if (nameErr != null) return nameErr;

    final pumpsErr = AppValidators.requiredField(
      c.pumpsDescription,
      'الطلمبات',
    );
    if (pumpsErr != null) return pumpsErr;

    final personErr = AppValidators.requiredField(
      c.authorizedPerson.name,
      'اسم المفوَّض',
    );
    if (personErr != null) return personErr;

    final idErr = AppValidators.requiredNationalId(
      c.authorizedPerson.nationalId,
    );
    if (idErr != null) return idErr;

    final companyErr = AppValidators.requiredField(c.companyName, 'اسم الشركة');
    if (companyErr != null) return companyErr;

    return null;
  }

  Future<bool> generatePreviewPdf() async {
    final issue = validateCertificate();
    if (issue != null) {
      emit(
        state.copyWith(
          status: AuthorizationFormStatus.error,
          errorMessage: issue,
        ),
      );
      return false;
    }

    emit(
      state.copyWith(
        status: AuthorizationFormStatus.generating,
        errorMessage: null,
      ),
    );
    try {
      final bytes = await _pdfGenerator.generatePdf(state.certificate);
      emit(
        state.copyWith(
          status: AuthorizationFormStatus.previewReady,
          generatedPdfBytes: bytes,
        ),
      );
      return true;
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthorizationFormStatus.error,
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
      var certificateToSave = state.certificate.copyWith(
        id: docId,
        createdAt: now,
      );

      // Give the saved document its own copy of a custom ID image so that
      // deleting another document (or changing settings) cannot break
      // regeneration from history.
      final imagePath = certificateToSave.authorizedPerson.idImagePath.trim();
      if (imagePath.isNotEmpty) {
        try {
          final docImagePath = await _fileService.copyIdImage(
            sourcePath: imagePath,
            prefix: 'doc_',
          );
          certificateToSave = certificateToSave.copyWith(
            authorizedPerson: certificateToSave.authorizedPerson.copyWith(
              idImagePath: docImagePath,
            ),
          );
        } catch (_) {
          // Keep the original path if copying fails.
        }
      }

      final pdfPath = await _fileService.savePdf(
        bytes: bytes,
        projectName: _fileBaseName,
      );

      final record = DocumentRecord(
        id: docId,
        documentType: AppConstants.authorizationDocType,
        projectName: certificateToSave.projectName.trim(),
        // Stored in owner/requesting columns so history search and cards
        // work for both document types without a schema change.
        ownerName: certificateToSave.authorizedPerson.name.trim(),
        requestingEntity: certificateToSave.companyName.trim(),
        createdAt: now,
        pdfPath: pdfPath,
        payloadJson: jsonEncode(certificateToSave.toJson()),
      );

      await _historyRepository.saveDocument(record);

      emit(
        state.copyWith(
          certificate: certificateToSave,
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
        pageFormat: AuthorizationPdfGenerator.pageFormat,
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
      if (result.type.name != 'done') {
        return AppStrings.errorOpeningFile;
      }
      return null;
    } catch (_) {
      return AppStrings.errorOpeningFile;
    }
  }
}
