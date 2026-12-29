import 'package:path/path.dart' as p;
import 'package:sqflite_common/sqflite.dart';
import 'package:thehammer_docs/core/database/database_factory_init.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';

class AppDatabase {
  AppDatabase({this._database, this._customPath});

  static const String documentsTable = 'documents';
  static const String settingsTable = 'app_settings';

  Database? _database;
  final String? _customPath;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    initDatabaseFactory();
    final dbPath =
        _customPath ??
        p.join(await getDatabasesPath(), AppConstants.databaseName);
    _database = await openDatabase(
      dbPath,
      version: AppConstants.databaseVersion,
      onCreate: onCreate,
    );
    return _database!;
  }

  static Future<void> onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $documentsTable (
        id TEXT PRIMARY KEY,
        document_type TEXT NOT NULL,
        project_name TEXT NOT NULL,
        owner_name TEXT NOT NULL,
        requesting_entity TEXT NOT NULL,
        created_at TEXT NOT NULL,
        pdf_path TEXT NOT NULL,
        payload_json TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_documents_created_at
      ON $documentsTable (created_at DESC)
    ''');

    await db.execute('''
      CREATE TABLE $settingsTable (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    final batch = db.batch();
    batch.insert(settingsTable, {
      'key': 'representative_name',
      'value': ApplicantInfo.initialDefaults.representativeName,
    });
    batch.insert(settingsTable, {
      'key': 'national_id',
      'value': ApplicantInfo.initialDefaults.nationalId,
    });
    batch.insert(settingsTable, {
      'key': 'phone_number',
      'value': ApplicantInfo.initialDefaults.phoneNumber,
    });
    batch.insert(settingsTable, {
      'key': 'company_name',
      'value': ApplicantInfo.initialDefaults.companyName,
    });
    batch.insert(settingsTable, {
      'key': 'authorized_name',
      'value': ApplicantInfo.initialDefaults.representativeName,
    });
    batch.insert(settingsTable, {
      'key': 'authorized_national_id',
      'value': ApplicantInfo.initialDefaults.nationalId,
    });
    batch.insert(settingsTable, {
      'key': 'authorized_id_image_path',
      'value': '',
    });
    batch.insert(settingsTable, {
      'key': 'authorization_company_name',
      'value': AuthorizationCertificate.defaultCompanyName,
    });
    batch.insert(settingsTable, {
      'key': 'authorization_commercial_register',
      'value': AuthorizationCertificate.defaultCommercialRegister,
    });
    batch.insert(settingsTable, {
      'key': 'auto_save_on_export',
      'value': 'true',
    });
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
