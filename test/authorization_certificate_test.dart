import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/utils/validators.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_cubit.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

// Fake 14-digit ID for tests only (not a real person's ID).
const _fakeNationalId = '12345678901234';

class _InMemorySettingsRepo implements SettingsRepository {
  AppSettings _current = AppSettings.initial;

  @override
  Future<AppSettings> loadSettings() async => _current;

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _current = settings;
  }

  @override
  Future<AppSettings> resetToDefaults() async {
    _current = AppSettings.initial;
    return _current;
  }
}

class _InMemoryHistoryRepo implements DocumentHistoryRepository {
  final Map<String, DocumentRecord> _store = {};

  @override
  Future<void> saveDocument(DocumentRecord record) async {
    _store[record.id] = record;
  }

  @override
  Future<List<DocumentRecord>> getDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  }) async {
    final q = query.trim();
    return _store.values
        .where(
          (doc) =>
              q.isEmpty ||
              doc.projectName.contains(q) ||
              doc.ownerName.contains(q) ||
              doc.requestingEntity.contains(q),
        )
        .toList();
  }

  @override
  Future<List<DocumentRecord>> getRecentDocuments({int limit = 5}) async =>
      (await getDocuments()).take(limit).toList();

  @override
  Future<DocumentsStats> getStats() async =>
      DocumentsStats(totalCount: _store.length, thisMonthCount: _store.length);

  @override
  Future<DocumentRecord?> getById(String id) async => _store[id];

  @override
  Future<void> deleteDocument(DocumentRecord record) async {
    _store.remove(record.id);
  }
}

AuthorizationCertificate _sampleCertificate({String idImagePath = ''}) {
  return AuthorizationCertificate(
    id: 'auth-1',
    projectNumber: 'P-100',
    projectName: 'مشروع برج الاختبار',
    pumpsDescription: 'مجموعة مضخات حريق كهرباء وديزل',
    authorizedPerson: AuthorizedPersonInfo(
      name: 'شخص مفوَّض للاختبار',
      nationalId: _fakeNationalId,
      idImagePath: idImagePath,
    ),
    createdAt: DateTime(2026, 12, 13),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthorizationCertificate entity', () {
    test('JSON round-trip preserves all fields including ID image path', () {
      final cert = _sampleCertificate(idImagePath: '/tmp/custom_id.png');
      final decoded = AuthorizationCertificate.fromJson(
        jsonDecode(jsonEncode(cert.toJson())) as Map<String, dynamic>,
      );
      expect(decoded, cert);
      expect(decoded.authorizedPerson.usesDefaultIdImage, isFalse);
    });

    test('defaults use template company/register and default ID image', () {
      final cert = AuthorizationCertificate(id: 'x');
      expect(cert.companyName, AuthorizationCertificate.defaultCompanyName);
      expect(
        cert.commercialRegister,
        AuthorizationCertificate.defaultCommercialRegister,
      );
      expect(cert.authorizedPerson.usesDefaultIdImage, isTrue);
    });

    test('DocumentRecord decodes only matching document type', () {
      final cert = _sampleCertificate();
      final record = DocumentRecord(
        id: cert.id,
        documentType: AppConstants.authorizationDocType,
        projectName: cert.projectName,
        ownerName: cert.authorizedPerson.name,
        requestingEntity: cert.companyName,
        createdAt: cert.createdAt,
        pdfPath: '/tmp/x.pdf',
        payloadJson: jsonEncode(cert.toJson()),
      );
      expect(record.isAuthorization, isTrue);
      expect(record.documentTitle, AppConstants.authorizationDocTitle);
      expect(record.decodeAuthorizationCertificate(), cert);
      expect(record.decodeFirePumpRequest(), isNull);
    });
  });

  group('Validators', () {
    test('requiredNationalId requires exactly 14 digits', () {
      expect(AppValidators.requiredNationalId(''), isNotNull);
      expect(AppValidators.requiredNationalId('12345'), isNotNull);
      expect(AppValidators.requiredNationalId(_fakeNationalId), isNull);
      expect(AppValidators.requiredNationalId('١٢٣٤٥٦٧٨٩٠١٢٣٤'), isNull);
    });

    test('toArabicIndicDigits converts ASCII digits only', () {
      expect(AppValidators.toArabicIndicDigits('425718'), '٤٢٥٧١٨');
      expect(AppValidators.toArabicIndicDigits('P-100'), 'P-١٠٠');
    });
  });

  group('AuthorizationPdfGenerator', () {
    test('generates a valid non-trivial PDF with default ID image', () async {
      final bytes = await AuthorizationPdfGenerator().generatePdf(
        _sampleCertificate(),
      );
      expect(bytes.length, greaterThan(20000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('generates PDF with a custom ID image file', () async {
      final tempDir = await Directory.systemTemp.createTemp('auth_pdf_test_');
      addTearDown(() => tempDir.delete(recursive: true));
      // Any valid PNG works as a stand-in custom ID image.
      final pngBytes = await File('assets/images/IETFS_Logo.png').readAsBytes();
      final imageFile = File(p.join(tempDir.path, 'custom.png'));
      await imageFile.writeAsBytes(pngBytes);

      final bytes = await AuthorizationPdfGenerator().generatePdf(
        _sampleCertificate(idImagePath: imageFile.path),
      );
      expect(bytes.length, greaterThan(5000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    test('falls back to default image when custom path is missing', () async {
      final bytes = await AuthorizationPdfGenerator().generatePdf(
        _sampleCertificate(idImagePath: '/nonexistent/missing.png'),
      );
      expect(bytes.length, greaterThan(20000));
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  });

  group('AuthorizationFormCubit', () {
    late Directory tempDir;
    late PdfFileService fileService;
    late _InMemorySettingsRepo settingsRepo;
    late _InMemoryHistoryRepo historyRepo;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('auth_cubit_test_');
      fileService = PdfFileService(
        documentsDirectoryProvider: () async => tempDir,
      );
      settingsRepo = _InMemorySettingsRepo();
      historyRepo = _InMemoryHistoryRepo();
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    AuthorizationFormCubit buildCubit() => AuthorizationFormCubit(
      pdfGenerator: AuthorizationPdfGenerator(),
      settingsRepository: settingsRepo,
      historyRepository: historyRepo,
      fileService: fileService,
    );

    test(
      'loads authorized defaults from settings with applicant fallback',
      () async {
        await settingsRepo.saveSettings(
          const AppSettings(
            defaultApplicant: ApplicantInfo(
              representativeName: 'مقدم طلب',
              nationalId: _fakeNationalId,
              phoneNumber: '01000000000',
            ),
            defaultAuthorizedPerson: AuthorizedPersonInfo(
              name: 'مفوَّض من الإعدادات',
              nationalId: '',
              idImagePath: '/tmp/settings_id.png',
            ),
            authorizationCompanyName: 'شركة الاختبار',
            authorizationCommercialRegister: '999999',
          ),
        );

        final cubit = buildCubit();
        await cubit.initializeDefaults();
        final cert = cubit.state.certificate;
        expect(cert.authorizedPerson.name, 'مفوَّض من الإعدادات');
        // Empty authorized ID falls back to the applicant national ID.
        expect(cert.authorizedPerson.nationalId, _fakeNationalId);
        expect(cert.authorizedPerson.idImagePath, '/tmp/settings_id.png');
        expect(cert.companyName, 'شركة الاختبار');
        expect(cert.commercialRegister, '999999');
        await cubit.close();
      },
    );

    test('validates required fields and national ID', () async {
      final cubit = buildCubit();
      await cubit.initializeDefaults();

      // Project name/pumps missing.
      expect(cubit.validateCertificate(), isNotNull);
      expect(await cubit.generatePreviewPdf(), isFalse);

      cubit.updateProjectInfo(
        projectName: 'مشروع اختبار',
        pumpsDescription: 'طلمبات اختبار',
      );
      cubit.updateAuthorizedPerson(nationalId: '123');
      expect(cubit.validateCertificate(), isNotNull);

      cubit.updateAuthorizedPerson(nationalId: _fakeNationalId);
      expect(cubit.validateCertificate(), isNull);
      await cubit.close();
    });

    test(
      'generates, saves to history, and copies custom ID image per doc',
      () async {
        final cubit = buildCubit();
        await cubit.initializeDefaults();
        cubit.updateProjectInfo(
          projectNumber: 'P-100',
          projectName: 'مشروع برج الاختبار',
          pumpsDescription: 'مجموعة مضخات حريق',
        );
        cubit.updateAuthorizedPerson(
          name: 'شخص مفوَّض للاختبار',
          nationalId: _fakeNationalId,
        );

        // Pick a custom ID image (copied into app storage by the cubit).
        final picked = File(p.join(tempDir.path, 'picked.png'));
        await picked.writeAsBytes(
          await File('assets/images/IETFS_Logo.png').readAsBytes(),
        );
        await cubit.setIdImageFromPath(picked.path);
        final formImagePath =
            cubit.state.certificate.authorizedPerson.idImagePath;
        expect(p.basename(formImagePath), startsWith('form_id_'));
        expect(await File(formImagePath).exists(), isTrue);

        expect(await cubit.generatePreviewPdf(), isTrue);
        final saved = await cubit.saveGeneratedDocument();
        expect(saved, isNotNull);
        expect(saved!.documentType, AppConstants.authorizationDocType);
        expect(saved.ownerName, 'شخص مفوَّض للاختبار');
        expect(await File(saved.pdfPath).exists(), isTrue);
        expect(p.basename(saved.pdfPath), contains('تفويض استلام شهادة'));

        // Saved payload references its own doc_ copy of the ID image.
        final decoded = saved.decodeAuthorizationCertificate();
        expect(decoded, isNotNull);
        expect(
          p.basename(decoded!.authorizedPerson.idImagePath),
          startsWith('doc_id_'),
        );
        expect(
          await File(decoded.authorizedPerson.idImagePath).exists(),
          isTrue,
        );

        // History search finds it by project and by authorized name.
        expect(
          (await historyRepo.getDocuments(query: 'برج الاختبار')).length,
          1,
        );
        expect(
          (await historyRepo.getDocuments(query: 'مفوَّض للاختبار')).length,
          1,
        );
        await cubit.close();
      },
    );

    test('resetIdImageToDefault returns to bundled image', () async {
      final cubit = buildCubit();
      final picked = File(p.join(tempDir.path, 'picked2.png'));
      await picked.writeAsBytes(Uint8List.fromList([1, 2, 3]));
      await cubit.setIdImageFromPath(picked.path);
      expect(
        cubit.state.certificate.authorizedPerson.usesDefaultIdImage,
        isFalse,
      );
      cubit.resetIdImageToDefault();
      expect(
        cubit.state.certificate.authorizedPerson.usesDefaultIdImage,
        isTrue,
      );
      await cubit.close();
    });
  });

  group('SettingsCubit authorization defaults', () {
    test('saves and resets authorized person/company defaults', () async {
      final repo = _InMemorySettingsRepo();
      final cubit = SettingsCubit(repo);
      await cubit.loadSettings();
      // Effective defaults: template name + applicant national ID fallback.
      expect(cubit.state.settings.defaultAuthorizedPerson.name, isNotEmpty);
      expect(
        cubit.state.settings.defaultAuthorizedPerson.nationalId,
        ApplicantInfo.initialDefaults.nationalId,
      );

      await cubit.saveSettings(
        representativeName: 'مقدم طلب',
        nationalId: _fakeNationalId,
        phoneNumber: '01000000000',
        companyName: '',
        autoSaveOnExport: true,
        authorizedName: 'مفوَّض جديد',
        authorizedNationalId: _fakeNationalId,
        authorizedIdImagePath: '/tmp/new_id.png',
        authorizationCompanyName: 'شركة جديدة',
        authorizationCommercialRegister: '111111',
      );
      expect(cubit.state.settings.defaultAuthorizedPerson.name, 'مفوَّض جديد');
      expect(
        cubit.state.settings.defaultAuthorizedPerson.idImagePath,
        '/tmp/new_id.png',
      );
      expect(cubit.state.settings.authorizationCompanyName, 'شركة جديدة');

      await cubit.resetToDefaults();
      expect(cubit.state.settings.defaultAuthorizedPerson.idImagePath, isEmpty);
      expect(
        cubit.state.settings.authorizationCompanyName,
        AuthorizationCertificate.defaultCompanyName,
      );
      await cubit.close();
    });
  });
}
