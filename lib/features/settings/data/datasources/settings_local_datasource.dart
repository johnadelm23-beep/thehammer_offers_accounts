import 'package:sqflite_common/sqflite.dart';
import 'package:thehammer_docs/core/database/app_database.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';

class SettingsLocalDataSource {
  SettingsLocalDataSource(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<AppSettings> loadSettings() async {
    final db = await _appDatabase.database;
    final rows = await db.query(AppDatabase.settingsTable);
    final map = {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };

    final applicant = ApplicantInfo(
      representativeName:
          map['representative_name'] ??
          ApplicantInfo.initialDefaults.representativeName,
      nationalId:
          map['national_id'] ?? ApplicantInfo.initialDefaults.nationalId,
      phoneNumber:
          map['phone_number'] ?? ApplicantInfo.initialDefaults.phoneNumber,
      companyName:
          map['company_name'] ?? ApplicantInfo.initialDefaults.companyName,
    );

    // Authorization keys were added after the first release. The settings
    // table is key-value, so missing keys simply fall back to the applicant
    // defaults / template defaults without a database version bump.
    return AppSettings(
      defaultApplicant: applicant,
      defaultAuthorizedPerson: AuthorizedPersonInfo(
        name: map['authorized_name'] ?? applicant.representativeName,
        nationalId: map['authorized_national_id'] ?? applicant.nationalId,
        idImagePath: map['authorized_id_image_path'] ?? '',
      ),
      authorizationCompanyName:
          map['authorization_company_name'] ??
          AuthorizationCertificate.defaultCompanyName,
      authorizationCommercialRegister:
          map['authorization_commercial_register'] ??
          AuthorizationCertificate.defaultCommercialRegister,
      priceOfferFooterPhone:
          map['price_offer_footer_phone'] ?? PriceOffer.defaultFooterPhone,
      priceOfferFooterAddress:
          map['price_offer_footer_address'] ?? PriceOffer.defaultFooterAddress,
      autoSaveOnExport: (map['auto_save_on_export'] ?? 'true') == 'true',
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await _appDatabase.database;
    final batch = db.batch();
    final entries = <String, String>{
      'representative_name': settings.defaultApplicant.representativeName
          .trim(),
      'national_id': settings.defaultApplicant.nationalId.trim(),
      'phone_number': settings.defaultApplicant.phoneNumber.trim(),
      'company_name': settings.defaultApplicant.companyName.trim(),
      'authorized_name': settings.defaultAuthorizedPerson.name.trim(),
      'authorized_national_id': settings.defaultAuthorizedPerson.nationalId
          .trim(),
      'authorized_id_image_path': settings.defaultAuthorizedPerson.idImagePath
          .trim(),
      'authorization_company_name': settings.authorizationCompanyName.trim(),
      'authorization_commercial_register': settings
          .authorizationCommercialRegister
          .trim(),
      'price_offer_footer_phone': settings.priceOfferFooterPhone.trim(),
      'price_offer_footer_address': settings.priceOfferFooterAddress.trim(),
      'auto_save_on_export': settings.autoSaveOnExport.toString(),
    };

    for (final entry in entries.entries) {
      batch.insert(AppDatabase.settingsTable, {
        'key': entry.key,
        'value': entry.value,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
