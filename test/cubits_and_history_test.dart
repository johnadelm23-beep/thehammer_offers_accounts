import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/applicant_info.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_cubit.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_state.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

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
  _InMemoryHistoryRepo(this._fileService);

  final PdfFileService _fileService;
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
    final q = query.trim().toLowerCase();
    final now = DateTime.now();
    return _store.values.where((doc) {
      if (q.isNotEmpty &&
          !doc.projectName.toLowerCase().contains(q) &&
          !doc.ownerName.toLowerCase().contains(q)) {
        return false;
      }
      if (dateFilter == DocumentDateFilter.thisMonth) {
        final start = DateTime(now.year, now.month, 1);
        if (doc.createdAt.isBefore(start)) return false;
      } else if (dateFilter == DocumentDateFilter.last30Days) {
        final start = now.subtract(const Duration(days: 30));
        if (doc.createdAt.isBefore(start)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<List<DocumentRecord>> getRecentDocuments({int limit = 5}) async {
    final all = await getDocuments();
    return all.take(limit).toList();
  }

  @override
  Future<DocumentsStats> getStats() async {
    final all = _store.values.toList();
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final monthCount =
        all.where((d) => !d.createdAt.isBefore(startOfMonth)).length;
    return DocumentsStats(totalCount: all.length, thisMonthCount: monthCount);
  }

  @override
  Future<DocumentRecord?> getById(String id) async => _store[id];

  @override
  Future<void> deleteDocument(DocumentRecord record) async {
    await _fileService.deleteOwnedFile(record.pdfPath);
    _store.remove(record.id);
  }
}

void main() {
  late Directory tempDir;
  late PdfFileService fileService;
  late _InMemorySettingsRepo settingsRepo;
  late _InMemoryHistoryRepo historyRepo;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('thehammer_docs_test_');
    fileService = PdfFileService(
      documentsDirectoryProvider: () async => tempDir,
    );
    settingsRepo = _InMemorySettingsRepo();
    historyRepo = _InMemoryHistoryRepo(fileService);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('SettingsCubit saves, loads, and resets applicant defaults', () async {
    final cubit = SettingsCubit(settingsRepo);
    await cubit.loadSettings();
    expect(
      cubit.state.settings.defaultApplicant,
      ApplicantInfo.initialDefaults,
    );

    await cubit.saveSettings(
      representativeName: 'محمد علي حسن',
      nationalId: '29001010101010',
      phoneNumber: '01001122334',
      companyName: 'THEHAMMER',
      autoSaveOnExport: false,
    );
    expect(cubit.state.status, SettingsStatus.saved);
    expect(
      cubit.state.settings.defaultApplicant.representativeName,
      'محمد علي حسن',
    );
    expect(cubit.state.settings.autoSaveOnExport, isFalse);

    await cubit.resetToDefaults();
    expect(
      cubit.state.settings.defaultApplicant,
      ApplicantInfo.initialDefaults,
    );
  });

  test(
      'FirePumpFormCubit loads settings defaults, validates, generates PDF, and saves to history',
      () async {
    await settingsRepo.saveSettings(
      const AppSettings(
        defaultApplicant: ApplicantInfo(
          representativeName: 'مهندس اختبار',
          nationalId: '29505050101234',
          phoneNumber: '01112223334',
        ),
      ),
    );

    final cubit = FirePumpFormCubit(
      pdfGenerator: FirePumpPdfGenerator(),
      settingsRepository: settingsRepo,
      historyRepository: historyRepo,
      fileService: fileService,
    );

    await cubit.initializeDefaults();
    expect(cubit.state.request.applicant.representativeName, 'مهندس اختبار');

    // Empty required project fields must fail validation on section 0
    expect(await cubit.generatePreviewPdf(), isFalse);
    expect(cubit.state.currentSectionIndex, 0);
    expect(cubit.state.errorMessage, isNotNull);

    // Fill required fields and generate PDF
    cubit.updateProjectInfo(
      projectName: 'مشروع مستشفى السلام',
      projectAddress: 'مدينة نصر - القاهرة',
      ownerName: 'هيئة المستشفيات',
      requiredFlowGpm: '750',
      requiredPressureBar: '9',
    );
    expect(await cubit.generatePreviewPdf(), isTrue);
    expect(cubit.state.generatedPdfBytes, isNotNull);

    // Save document and verify PDF file uses the Arabic project name
    final saved = await cubit.saveGeneratedDocument();
    expect(saved, isNotNull);
    expect(saved!.documentType, AppConstants.firePumpDocType);
    expect(await File(saved.pdfPath).exists(), isTrue);
    expect(p.basename(saved.pdfPath), 'مشروع مستشفى السلام.pdf');
    expect(
      p.isWithin(
        p.join(tempDir.path, AppConstants.generatedDocsDirName),
        saved.pdfPath,
      ),
      isTrue,
    );

    // Duplicate project names must produce (2).pdf, (3).pdf without overwriting
    final dupPath2 = await fileService.savePdf(
      bytes: cubit.state.generatedPdfBytes!,
      projectName: 'مشروع مستشفى السلام',
    );
    final dupPath3 = await fileService.savePdf(
      bytes: cubit.state.generatedPdfBytes!,
      projectName: 'مشروع مستشفى السلام',
    );
    expect(p.basename(dupPath2), 'مشروع مستشفى السلام (2).pdf');
    expect(p.basename(dupPath3), 'مشروع مستشفى السلام (3).pdf');
    expect(await File(saved.pdfPath).exists(), isTrue);
    expect(await File(dupPath2).exists(), isTrue);
    expect(await File(dupPath3).exists(), isTrue);

    // Verify HistoryCubit search and delete removes file + DB record
    final historyCubit = HistoryCubit(historyRepo);
    await historyCubit.loadDocuments();
    expect(historyCubit.state.documents.length, 1);

    await historyCubit.loadDocuments(query: 'السلام');
    expect(historyCubit.state.documents.length, 1);

    await historyCubit.loadDocuments(query: 'غير موجود');
    expect(historyCubit.state.documents, isEmpty);

    await historyCubit.loadDocuments(query: '');
    final deleted = await historyCubit.deleteDocument(saved);
    expect(deleted, isTrue);
    expect(historyCubit.state.documents, isEmpty);
    expect(await File(saved.pdfPath).exists(), isFalse);
  });

  test('FirePumpFormCubit catches negative component capacity on section 1',
      () {
    final cubit = FirePumpFormCubit(
      pdfGenerator: FirePumpPdfGenerator(),
      settingsRepository: settingsRepo,
      historyRepository: historyRepo,
      fileService: fileService,
      initialRequest: FirePumpRequest(
        id: 'r1',
        projectName: 'مشروع تجريبي',
        projectAddress: 'الجيزة',
      ),
    );

    cubit.updateComponent(
      1,
      cubit.state.componentAt(1).copyWith(powerHp: '-100'),
    );

    final issue = cubit.validateRequest();
    expect(issue, isNotNull);
    expect(issue!.sectionIndex, 1);
  });
}

