import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thehammer_docs/app/app.dart';
import 'package:thehammer_docs/app/router/app_router.dart';
import 'package:thehammer_docs/app/theme/app_theme.dart';
import 'package:thehammer_docs/core/constants/app_constants.dart';
import 'package:thehammer_docs/core/constants/app_strings.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/core/database/app_database.dart';
import 'package:thehammer_docs/features/accounts/data/accounts_repository.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_cubit.dart';
import 'package:thehammer_docs/features/documents_history/domain/entities/document_record.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/pump_component.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_cubit.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_cubit.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/price_offer_pdf_generator.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

class _FakeSettingsRepo implements SettingsRepository {
  @override
  Future<AppSettings> loadSettings() async => AppSettings.initial;

  @override
  Future<AppSettings> resetToDefaults() async => AppSettings.initial;

  @override
  Future<void> saveSettings(AppSettings settings) async {}
}

class _FakeHistoryRepo implements DocumentHistoryRepository {
  @override
  Future<void> deleteDocument(DocumentRecord record) async {}

  @override
  Future<DocumentRecord?> getById(String id) async => null;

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
  Future<void> saveDocument(DocumentRecord record) async {}
}

void main() {
  setUp(() async {
    await sl.reset();
    final settingsRepo = _FakeSettingsRepo();
    final historyRepo = _FakeHistoryRepo();
    final fileService = PdfFileService();
    final pdfGen = FirePumpPdfGenerator();

    sl.registerSingleton<SettingsRepository>(settingsRepo);
    sl.registerSingleton<DocumentHistoryRepository>(historyRepo);
    sl.registerSingleton<PdfFileService>(fileService);
    sl.registerSingleton<DocumentGenerator<FirePumpRequest>>(pdfGen);
    final authPdfGen = AuthorizationPdfGenerator();
    sl.registerSingleton<DocumentGenerator<AuthorizationCertificate>>(
      authPdfGen,
    );
    sl.registerSingleton<AccountsRepository>(AccountsRepository(AppDatabase()));
    sl.registerSingleton<HomeCubit>(HomeCubit(historyRepo)..loadDashboard());
    sl.registerSingleton<HistoryCubit>(
      HistoryCubit(historyRepo)..loadDocuments(),
    );
    sl.registerSingleton<SettingsCubit>(
      SettingsCubit(settingsRepo)..loadSettings(),
    );
    sl.registerFactoryParam<
      AuthorizationFormCubit,
      AuthorizationCertificate?,
      void
    >(
      (initial, _) => AuthorizationFormCubit(
        pdfGenerator: authPdfGen,
        settingsRepository: settingsRepo,
        historyRepository: historyRepo,
        fileService: fileService,
        initialCertificate: initial,
      ),
    );
    sl.registerSingleton<DocumentGenerator<PriceOffer>>(PriceOfferPdfGenerator());
    sl.registerFactoryParam<PriceOfferFormCubit, PriceOffer?, void>(
      (initial, _) => PriceOfferFormCubit(
        pdfGenerator: PriceOfferPdfGenerator(),
        settingsRepository: settingsRepo,
        historyRepository: historyRepo,
        fileService: fileService,
        initialOffer: initial,
      ),
    );
    sl.registerFactoryParam<FirePumpFormCubit, FirePumpRequest?, void>(
      (initial, _) => FirePumpFormCubit(
        pdfGenerator: pdfGen,
        settingsRepository: settingsRepo,
        historyRepository: historyRepo,
        fileService: fileService,
        initialRequest: initial,
      ),
    );
  });

  testWidgets(
    'Splash screen keeps red background and displays both company logos',
    (tester) async {
      await tester.pumpWidget(const App(initialRoute: AppRouter.splash));
      expect(find.byType(Image), findsNWidgets(2));
      final splashScaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).first,
      );
      expect(splashScaffold.backgroundColor, AppTheme.splashBackground);
      // Advance past the 1600ms splash timer so no pending timers remain.
      await tester.pump(const Duration(milliseconds: 1700));
      await tester.pumpAndSettle();
      expect(find.text('عروض السعر'), findsOneWidget);
      expect(find.text('الحسابات'), findsOneWidget);
    },
  );

  testWidgets(
    'App renders RTL Arabic dashboard with navy and orange theme and navigates to form',
    (tester) async {
      await tester.pumpWidget(const App(initialRoute: AppRouter.home));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.appTitle), findsOneWidget);
      expect(find.text('عروض السعر'), findsOneWidget);
      expect(find.text(AppStrings.navHistory), findsWidgets);
      expect(find.text(AppStrings.navSettings), findsWidgets);

      final directionality = tester.widget<Directionality>(
        find.byType(Directionality).first,
      );
      expect(directionality.textDirection, TextDirection.rtl);

      final theme = Theme.of(tester.element(find.text(AppStrings.appTitle)));
      expect(theme.colorScheme.primary, const Color(0xFF0F2342));
      expect(theme.colorScheme.secondary, const Color(0xFFE86A17));

      await tester.tap(find.text('عروض السعر'));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.offerProjectLabel), findsWidgets);
    },
  );

  testWidgets('Dashboard shows accounts card and navigates to accounts', (
    tester,
  ) async {
    await tester.pumpWidget(const App(initialRoute: AppRouter.home));
    await tester.pumpAndSettle();
    expect(find.text('الحسابات'), findsOneWidget);
    await tester.ensureVisible(find.text('الحسابات'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الحسابات'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('فاتورة جديدة'), findsOneWidget);
  });

}
