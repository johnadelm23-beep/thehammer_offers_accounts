import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/authorization_prefill_mapper.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorized_person_info.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_cubit.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

// Fake data only (not a real project/person).
FirePumpRequest _fullRequest() {
  return FirePumpRequest(
    id: 'req-1',
    projectName: 'مشروع برج الاختبار',
    requiredFlowGpm: '1000',
    requiredPressureBar: '10',
    components: const [
      PumpComponent(
        type: PumpComponentType.electricPump,
        brand: 'Patterson',
        model: 'ABC-100',
        countryOfOrigin: 'أمريكا',
        serialNumber: 'SN-E-1',
        flowRateGpm: '1000',
        pressureBar: '10',
      ),
      PumpComponent(
        type: PumpComponentType.electricMotor,
        brand: 'WEG',
        model: 'M-50',
        countryOfOrigin: 'البرازيل',
        serialNumber: 'SN-E-2',
        powerHp: '150',
      ),
      PumpComponent(
        type: PumpComponentType.electricControlPanel,
        brand: 'Firetrol',
        model: 'FTA-1',
        serialNumber: 'SN-E-3',
      ),
      PumpComponent(
        type: PumpComponentType.dieselPump,
        brand: 'Patterson',
        model: 'ABC-100D',
        countryOfOrigin: 'أمريكا',
        serialNumber: 'SN-D-1',
        flowRateGpm: '1000',
        pressureBar: '10',
      ),
      PumpComponent(
        type: PumpComponentType.dieselEngine,
        brand: 'Cummins',
        model: 'C-200',
        serialNumber: 'SN-D-2',
        powerHp: '180',
      ),
      PumpComponent(
        type: PumpComponentType.dieselControlPanel,
        brand: 'Firetrol',
        model: 'FTA-2',
        controlPanelCapacity: '24V',
      ),
    ],
  );
}

class _SettingsRepo implements SettingsRepository {
  _SettingsRepo(this._settings);

  final AppSettings _settings;

  @override
  Future<AppSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(AppSettings settings) async {}

  @override
  Future<AppSettings> resetToDefaults() async => _settings;
}

class _HistoryRepo implements DocumentHistoryRepository {
  @override
  Future<void> saveDocument(DocumentRecord record) async {}

  @override
  Future<List<DocumentRecord>> getDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  }) async => const [];

  @override
  Future<List<DocumentRecord>> getRecentDocuments({int limit = 5}) async =>
      const [];

  @override
  Future<DocumentsStats> getStats() async =>
      const DocumentsStats(totalCount: 0, thisMonthCount: 0);

  @override
  Future<DocumentRecord?> getById(String id) async => null;

  @override
  Future<void> deleteDocument(DocumentRecord record) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthorizationPrefillMapper', () {
    test('prefills project name and full pumps description', () {
      final cert = AuthorizationPrefillMapper.fromFirePumpRequest(
        _fullRequest(),
        id: 'auth-prefill',
      );

      expect(cert.id, 'auth-prefill');
      expect(cert.projectName, 'مشروع برج الاختبار');
      // Fire-pump request has no project number: left for the user.
      expect(cert.projectNumber, isEmpty);
      // Person/company stay at template defaults so settings can merge.
      expect(cert.authorizedPerson, AuthorizedPersonInfo.initialDefaults);
      expect(cert.companyName, AuthorizationCertificate.defaultCompanyName);

      expect(
        cert.pumpsDescription,
        'مجموعة المضخة الكهربائية:\n'
        '- المضخة: Patterson – موديل ABC-100 – سيريال SN-E-1 – أمريكا – '
        '1000 GPM / 10 Bar\n'
        '- الموتور الكهربائي: WEG – موديل M-50 – سيريال SN-E-2 – البرازيل – '
        '150 HP\n'
        '- لوحة التحكم: Firetrol – موديل FTA-1 – سيريال SN-E-3\n'
        'مجموعة مضخة الديزل:\n'
        '- المضخة: Patterson – موديل ABC-100D – سيريال SN-D-1 – أمريكا – '
        '1000 GPM / 10 Bar\n'
        '- محرك الديزل: Cummins – موديل C-200 – سيريال SN-D-2 – 180 HP\n'
        '- لوحة التحكم: Firetrol – موديل FTA-2 – 24V',
      );
    });

    test('skips empty fields and fully-empty components', () {
      final request = FirePumpRequest(
        id: 'req-2',
        projectName: 'مشروع جزئي',
        components: const [
          PumpComponent(
            type: PumpComponentType.electricPump,
            brand: 'Grundfos',
            flowRateGpm: '750',
          ),
          // electricMotor / electricControlPanel / diesel system: empty.
        ],
      );

      expect(
        AuthorizationPrefillMapper.describePumps(request),
        'مجموعة المضخة الكهربائية:\n- المضخة: Grundfos – 750 GPM',
      );
    });

    test('capacity units follow component role', () {
      final request = FirePumpRequest(
        id: 'req-3',
        components: const [
          PumpComponent(
            type: PumpComponentType.dieselEngine,
            brand: 'Cummins',
            // Wrong-role values must not leak into the description.
            flowRateGpm: '999',
            pressureBar: '99',
            powerHp: '200',
          ),
        ],
      );

      final description = AuthorizationPrefillMapper.describePumps(request);
      expect(description, contains('200 HP'));
      expect(description, isNot(contains('999')));
      expect(description, isNot(contains('GPM')));
    });

    test('falls back to required capacity, else empty description', () {
      final requiredOnly = FirePumpRequest(
        id: 'req-4',
        projectName: 'مشروع بدون مكونات',
        requiredFlowGpm: '500',
        requiredPressureBar: '8',
      );
      expect(
        AuthorizationPrefillMapper.describePumps(requiredOnly),
        'مجموعة مضخات حريق بقدرة مطلوبة 500 GPM / 8 Bar',
      );

      final empty = FirePumpRequest(id: 'req-5', projectName: 'فارغ');
      final cert = AuthorizationPrefillMapper.fromFirePumpRequest(empty);
      expect(cert.projectName, 'فارغ');
      expect(cert.pumpsDescription, isEmpty);
    });
  });

  group('AuthorizationFormCubit prefill', () {
    test(
      'merges settings defaults without wiping prefilled project/pumps',
      () async {
        const settings = AppSettings(
          defaultApplicant: ApplicantInfo(
            representativeName: 'مقدم طلب',
            nationalId: '12345678901234',
            phoneNumber: '01000000000',
          ),
          defaultAuthorizedPerson: AuthorizedPersonInfo(
            name: 'مفوَّض من الإعدادات',
            nationalId: '12345678901234',
            idImagePath: '/tmp/settings_id.png',
          ),
          authorizationCompanyName: 'شركة الاختبار',
          authorizationCommercialRegister: '999999',
        );

        final prefilled = AuthorizationPrefillMapper.fromFirePumpRequest(
          _fullRequest(),
        );
        final cubit = AuthorizationFormCubit(
          pdfGenerator: AuthorizationPdfGenerator(),
          settingsRepository: _SettingsRepo(settings),
          historyRepository: _HistoryRepo(),
          fileService: PdfFileService(
            documentsDirectoryProvider: () async => Directory.systemTemp,
          ),
          initialCertificate: prefilled,
        );

        await cubit.initializeDefaults();
        var cert = cubit.state.certificate;
        expect(cert.projectName, 'مشروع برج الاختبار');
        expect(cert.pumpsDescription, prefilled.pumpsDescription);
        expect(cert.authorizedPerson.name, 'مفوَّض من الإعدادات');
        expect(cert.authorizedPerson.idImagePath, '/tmp/settings_id.png');
        expect(cert.companyName, 'شركة الاختبار');
        expect(cert.commercialRegister, '999999');
        expect(cubit.validateCertificate(), isNull);

        // Restore-defaults must not wipe the prefilled project/pumps.
        cubit.updateAuthorizedPerson(name: 'اسم مؤقت');
        await cubit.restoreDefaultsFromSettings();
        cert = cubit.state.certificate;
        expect(cert.authorizedPerson.name, 'مفوَّض من الإعدادات');
        expect(cert.projectName, 'مشروع برج الاختبار');
        expect(cert.pumpsDescription, prefilled.pumpsDescription);

        await cubit.close();
      },
    );
  });
}
