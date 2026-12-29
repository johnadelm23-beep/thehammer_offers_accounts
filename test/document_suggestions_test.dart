// ignore_for_file: deprecated_member_use
// (material.dart import matches the rest of the codebase.)

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_cubit.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/screens/authorization_form_screen.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_suggestions.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_suggestions_service.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/widgets/component_expansion_card.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/widgets/project_info_section.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

// Fake data only (not real projects/people).
DocumentRecord _firePumpRecord(
  FirePumpRequest request, {
  required DateTime createdAt,
}) {
  return DocumentRecord(
    id: request.id,
    documentType: AppConstants.firePumpDocType,
    projectName: request.projectName,
    ownerName: request.ownerName,
    requestingEntity: request.requestingEntity,
    createdAt: createdAt,
    pdfPath: '/tmp/${request.id}.pdf',
    payloadJson: jsonEncode(request.toJson()),
  );
}

DocumentRecord _authRecord(
  AuthorizationCertificate cert, {
  required DateTime createdAt,
}) {
  return DocumentRecord(
    id: cert.id,
    documentType: AppConstants.authorizationDocType,
    projectName: cert.projectName,
    ownerName: cert.authorizedPerson.name,
    requestingEntity: cert.companyName,
    createdAt: createdAt,
    pdfPath: '/tmp/${cert.id}.pdf',
    payloadJson: jsonEncode(cert.toJson()),
  );
}

FirePumpRequest _request({
  String id = 'req-1',
  String projectName = 'مشروع برج الاختبار',
  String projectAddress = 'شارع الاختبار، القاهرة',
  String ownerName = 'شركة المالك التجريبية',
  String requestingEntity = 'جهة الاختبار الطالبة',
  List<PumpComponent>? components,
}) {
  return FirePumpRequest(
    id: id,
    projectName: projectName,
    projectAddress: projectAddress,
    ownerName: ownerName,
    requestingEntity: requestingEntity,
    consultantReportInfo: 'تقرير استشاري تجريبي',
    components:
        components ??
        const [
          PumpComponent(
            type: PumpComponentType.electricPump,
            brand: 'Patterson',
            model: 'ABC-100',
          ),
          PumpComponent(
            type: PumpComponentType.electricMotor,
            brand: 'WEG',
            model: 'M-50',
          ),
        ],
  );
}

class _ThrowingHistoryRepo implements DocumentHistoryRepository {
  @override
  Future<List<DocumentRecord>> getDocuments({
    String query = '',
    DocumentDateFilter dateFilter = DocumentDateFilter.all,
  }) async => throw StateError('boom');

  @override
  Future<void> saveDocument(DocumentRecord record) async {}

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

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettings> loadSettings() async => AppSettings.initial;

  @override
  Future<AppSettings> resetToDefaults() async => AppSettings.initial;

  @override
  Future<void> saveSettings(AppSettings settings) async {}
}

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, _) => MaterialApp(
      theme: AppTheme.buildTheme(),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DocumentSuggestions.fromRecords', () {
    test('merges same project across document types, newest fields win', () {
      final suggestions = DocumentSuggestions.fromRecords([
        _firePumpRecord(_request(), createdAt: DateTime(2026, 1, 1)),
        _authRecord(
          AuthorizationCertificate(
            id: 'auth-1',
            projectName: '  مشروع برج الاختبار ',
            projectNumber: 'P-42',
          ),
          createdAt: DateTime(2026, 2, 1),
        ),
        _firePumpRecord(
          _request(
            id: 'req-2',
            projectAddress: '',
            ownerName: 'مالك أحدث',
            requestingEntity: '',
          ),
          createdAt: DateTime(2026, 3, 1),
        ),
      ]);

      expect(suggestions.projects, hasLength(1));
      final project = suggestions.projects.single;
      expect(project.name, 'مشروع برج الاختبار');
      expect(project.projectNumber, 'P-42');
      expect(project.ownerName, 'مالك أحدث');
      // Older non-empty values fill gaps left by newer records.
      expect(project.address, 'شارع الاختبار، القاهرة');
      expect(project.requestingEntity, 'جهة الاختبار الطالبة');
    });

    test('dedupes owners/entities/brands/models, most recent first', () {
      final suggestions = DocumentSuggestions.fromRecords([
        _firePumpRecord(_request(id: 'old'), createdAt: DateTime(2026, 1, 1)),
        _firePumpRecord(
          _request(
            id: 'new',
            projectName: 'مشروع آخر',
            ownerName: ' شركة المالك التجريبية',
            requestingEntity: 'جهة أحدث',
            components: const [
              PumpComponent(
                type: PumpComponentType.electricPump,
                brand: 'patterson',
                model: 'XYZ-9',
              ),
              PumpComponent(
                type: PumpComponentType.dieselEngine,
                brand: 'Cummins',
                model: 'C-200',
              ),
            ],
          ),
          createdAt: DateTime(2026, 2, 1),
        ),
      ]);

      expect(suggestions.projects.map((p) => p.name), [
        'مشروع آخر',
        'مشروع برج الاختبار',
      ]);
      expect(suggestions.owners, ['شركة المالك التجريبية']);
      expect(suggestions.requestingEntities, [
        'جهة أحدث',
        'جهة الاختبار الطالبة',
      ]);
      expect(suggestions.brands, ['patterson', 'Cummins', 'WEG']);
      expect(suggestions.allModels, ['XYZ-9', 'C-200', 'ABC-100', 'M-50']);
    });

    test('skips corrupt and unknown payloads', () {
      final suggestions = DocumentSuggestions.fromRecords([
        DocumentRecord(
          id: 'bad-1',
          documentType: AppConstants.firePumpDocType,
          projectName: 'مشروع تالف',
          ownerName: '',
          requestingEntity: '',
          createdAt: DateTime(2026, 3, 1),
          pdfPath: '/tmp/bad.pdf',
          payloadJson: 'not json {',
        ),
        DocumentRecord(
          id: 'bad-2',
          documentType: 'unknown_type',
          projectName: 'مشروع مجهول',
          ownerName: '',
          requestingEntity: '',
          createdAt: DateTime(2026, 2, 1),
          pdfPath: '/tmp/bad2.pdf',
          payloadJson: '{}',
        ),
        _firePumpRecord(_request(), createdAt: DateTime(2026, 1, 1)),
      ]);

      expect(suggestions.projects.map((p) => p.name), ['مشروع برج الاختبار']);
    });

    test('models are filtered by brand, unknown brand falls back to all', () {
      final suggestions = DocumentSuggestions.fromRecords([
        _firePumpRecord(_request(), createdAt: DateTime(2026, 1, 1)),
      ]);

      expect(suggestions.modelsMatching(brand: 'Patterson', query: 'A'), [
        'ABC-100',
      ]);
      expect(
        suggestions.modelsMatching(brand: 'patterson', query: 'M'),
        isEmpty,
      );
      expect(suggestions.modelsMatching(brand: '', query: 'M'), ['M-50']);
      expect(suggestions.modelsMatching(brand: 'UnknownBrand', query: 'M'), [
        'M-50',
      ]);
    });

    test('matching: prefix first, exact value excluded, Arabic variants', () {
      final suggestions = DocumentSuggestions.fromRecords([
        _firePumpRecord(
          _request(id: 'a', projectName: 'برج مستشفى الاختبار'),
          createdAt: DateTime(2026, 3, 1),
        ),
        _firePumpRecord(
          _request(id: 'b', projectName: 'مستشفي السلام التجريبي'),
          createdAt: DateTime(2026, 1, 1),
        ),
      ]);

      // Typing ى still matches the ي spelling; prefix beats contains
      // even though the contains match is more recent.
      expect(suggestions.projectsMatching('مستشفى').map((p) => p.name), [
        'مستشفي السلام التجريبي',
        'برج مستشفى الاختبار',
      ]);
      expect(suggestions.projectsMatching('برج مستشفى الاختبار'), isEmpty);
      expect(suggestions.projectsMatching(''), isEmpty);
      expect(suggestions.projectsMatching('لا يوجد'), isEmpty);
    });

    test('service degrades to empty suggestions on failure', () async {
      final service = DocumentSuggestionsService(_ThrowingHistoryRepo());
      expect(await service.load(), DocumentSuggestions.empty);
    });
  });

  group('Autocomplete UI', () {
    final suggestions = DocumentSuggestions.fromRecords([
      _firePumpRecord(_request(), createdAt: DateTime(2026, 1, 1)),
      _authRecord(
        AuthorizationCertificate(
          id: 'auth-1',
          projectName: 'مشروع برج الاختبار',
          projectNumber: 'P-42',
        ),
        createdAt: DateTime(2026, 2, 1),
      ),
    ]);

    testWidgets('picking a project fills related fire-pump fields', (
      tester,
    ) async {
      final captured = <String, String?>{};
      await tester.pumpWidget(
        _wrap(
          ProjectInfoSection(
            request: FirePumpRequest(id: 'new'),
            suggestions: suggestions,
            onChanged:
                ({
                  projectName,
                  projectAddress,
                  ownerName,
                  requestingEntity,
                  consultantReportInfo,
                  requiredFlowGpm,
                  requiredPressureBar,
                }) {
                  captured.addAll({
                    'projectName': projectName,
                    'projectAddress': projectAddress,
                    'ownerName': ownerName,
                    'requestingEntity': requestingEntity,
                  });
                },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'برج');
      await tester.pumpAndSettle();
      expect(find.text('مشروع برج الاختبار'), findsOneWidget);

      await tester.tap(find.text('مشروع برج الاختبار'));
      await tester.pumpAndSettle();

      expect(captured['projectName'], 'مشروع برج الاختبار');
      expect(captured['projectAddress'], 'شارع الاختبار، القاهرة');
      expect(captured['ownerName'], 'شركة المالك التجريبية');
      expect(captured['requestingEntity'], 'جهة الاختبار الطالبة');
      // Controllers show the filled values too.
      expect(find.text('شارع الاختبار، القاهرة'), findsOneWidget);
      expect(find.text('شركة المالك التجريبية'), findsWidgets);
    });

    testWidgets('brand then model autocomplete in component card', (
      tester,
    ) async {
      var component = const PumpComponent(type: PumpComponentType.electricPump);
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => ListView(
              children: [
                ComponentExpansionCard(
                  index: 0,
                  component: component,
                  initiallyExpanded: true,
                  suggestions: suggestions,
                  onChanged: (updated) => setState(() => component = updated),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).first, 'Pat');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Patterson'));
      await tester.pumpAndSettle();
      expect(component.brand, 'Patterson');

      await tester.enterText(find.byType(TextFormField).at(1), 'ABC');
      await tester.pumpAndSettle();
      await tester.tap(find.text('ABC-100'));
      await tester.pumpAndSettle();
      expect(component.model, 'ABC-100');
      expect(component.brand, 'Patterson');
    });

    testWidgets('authorization project pick fills project number', (
      tester,
    ) async {
      await sl.reset();
      final settingsRepo = _FakeSettingsRepo();
      final historyRepo = _ThrowingHistoryRepo();
      final fileService = PdfFileService();
      final pdfGen = AuthorizationPdfGenerator();
      sl.registerSingleton<SettingsRepository>(settingsRepo);
      sl.registerSingleton<DocumentHistoryRepository>(historyRepo);
      sl.registerSingleton<PdfFileService>(fileService);
      sl.registerSingleton<DocumentGenerator<AuthorizationCertificate>>(pdfGen);
      sl.registerFactoryParam<
        AuthorizationFormCubit,
        AuthorizationCertificate?,
        void
      >(
        (initial, _) => AuthorizationFormCubit(
          pdfGenerator: pdfGen,
          settingsRepository: settingsRepo,
          historyRepository: historyRepo,
          fileService: fileService,
          initialCertificate: initial,
        ),
      );

      await tester.pumpWidget(
        _wrap(AuthorizationFormScreen(suggestionsOverride: suggestions)),
      );
      await tester.pumpAndSettle();

      // Fields: project number, project name, pumps, ...
      await tester.enterText(find.byType(TextFormField).at(1), 'برج');
      await tester.pumpAndSettle();
      expect(find.text('مشروع برج الاختبار'), findsOneWidget);

      await tester.tap(find.text('مشروع برج الاختبار'));
      await tester.pumpAndSettle();

      expect(find.text('P-42'), findsOneWidget);
    });
  });
}
