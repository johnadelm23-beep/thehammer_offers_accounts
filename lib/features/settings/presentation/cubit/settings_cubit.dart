import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_state.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository, {PdfFileService? fileService})
    : _fileService = fileService ?? PdfFileService(),
      super(const SettingsState());

  final SettingsRepository _repository;
  final PdfFileService _fileService;

  /// Fills empty authorized-person fields from the applicant defaults so the
  /// settings form always shows the effective values.
  AppSettings _normalized(AppSettings settings) {
    return settings.copyWith(
      defaultAuthorizedPerson: settings.effectiveAuthorizedPerson,
    );
  }

  Future<void> loadSettings() async {
    emit(state.copyWith(status: SettingsStatus.loading));
    try {
      final settings = await _repository.loadSettings();
      emit(
        state.copyWith(
          status: SettingsStatus.loaded,
          settings: _normalized(settings),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: AppStrings.errorGeneric,
        ),
      );
    }
  }

  Future<void> saveSettings({
    required String representativeName,
    required String nationalId,
    required String phoneNumber,
    required String companyName,
    required bool autoSaveOnExport,
    String? authorizedName,
    String? authorizedNationalId,
    String? authorizedIdImagePath,
    String? authorizationCompanyName,
    String? authorizationCommercialRegister,
    String? priceOfferFooterPhone,
    String? priceOfferFooterAddress,
  }) async {
    emit(state.copyWith(status: SettingsStatus.saving));
    try {
      final current = state.settings;
      final updated = AppSettings(
        defaultApplicant: ApplicantInfo(
          representativeName: representativeName.trim(),
          nationalId: AppValidators.normalizeDigits(nationalId.trim()),
          phoneNumber: AppValidators.normalizeDigits(phoneNumber.trim()),
          companyName: companyName.trim(),
        ),
        defaultAuthorizedPerson: AuthorizedPersonInfo(
          name: (authorizedName ?? current.defaultAuthorizedPerson.name).trim(),
          nationalId: AppValidators.normalizeDigits(
            (authorizedNationalId ?? current.defaultAuthorizedPerson.nationalId)
                .trim(),
          ),
          idImagePath:
              (authorizedIdImagePath ??
                      current.defaultAuthorizedPerson.idImagePath)
                  .trim(),
        ),
        authorizationCompanyName:
            (authorizationCompanyName ?? current.authorizationCompanyName)
                .trim(),
        authorizationCommercialRegister: AppValidators.normalizeDigits(
          (authorizationCommercialRegister ??
                  current.authorizationCommercialRegister)
              .trim(),
        ),
        priceOfferFooterPhone:
            (priceOfferFooterPhone ?? current.priceOfferFooterPhone).trim(),
        priceOfferFooterAddress:
            (priceOfferFooterAddress ?? current.priceOfferFooterAddress).trim(),
        autoSaveOnExport: autoSaveOnExport,
      );
      await _repository.saveSettings(updated);
      emit(
        state.copyWith(
          status: SettingsStatus.saved,
          settings: _normalized(updated),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: AppStrings.errorGeneric,
        ),
      );
    }
  }

  /// Copies a gallery-picked ID-card image into app storage and returns the
  /// stored path, to be persisted when the user saves settings. Returns
  /// `null` when copying fails.
  Future<String?> prepareDefaultIdImage(String sourcePath) async {
    try {
      return await _fileService.copyIdImage(
        sourcePath: sourcePath,
        prefix: 'settings_',
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: AppStrings.errorPickingImage,
        ),
      );
      return null;
    }
  }

  Future<void> resetToDefaults() async {
    emit(state.copyWith(status: SettingsStatus.saving));
    try {
      final defaults = await _repository.resetToDefaults();
      emit(
        state.copyWith(
          status: SettingsStatus.saved,
          settings: _normalized(defaults),
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SettingsStatus.error,
          errorMessage: AppStrings.errorGeneric,
        ),
      );
    }
  }
}
