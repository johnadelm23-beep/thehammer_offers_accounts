import 'package:get_it/get_it.dart';
import 'package:thehammer_docs/core/database/app_database.dart';
import 'package:thehammer_docs/features/accounts/data/accounts_repository.dart';
import 'package:thehammer_docs/features/authorization_certificate/domain/entities/authorization_certificate.dart';
import 'package:thehammer_docs/features/authorization_certificate/presentation/cubit/authorization_form_cubit.dart';
import 'package:thehammer_docs/features/cash_receipt/domain/entities/cash_receipt.dart';
import 'package:thehammer_docs/features/cash_receipt/presentation/cubit/cash_receipt_form_cubit.dart';
import 'package:thehammer_docs/features/documents_history/data/datasources/document_history_local_datasource.dart';
import 'package:thehammer_docs/features/documents_history/data/repositories/document_history_repository_impl.dart';
import 'package:thehammer_docs/features/documents_history/domain/repositories/document_history_repository.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_pdf_service.dart';
import 'package:thehammer_docs/features/documents_history/domain/services/document_suggestions_service.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/fire_pump_request/domain/entities/fire_pump_request.dart';
import 'package:thehammer_docs/features/fire_pump_request/presentation/cubit/fire_pump_form_cubit.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/features/price_offer/domain/entities/price_offer.dart';
import 'package:thehammer_docs/features/price_offer/presentation/cubit/price_offer_form_cubit.dart';
import 'package:thehammer_docs/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:thehammer_docs/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:thehammer_docs/services/document_generator/authorization_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/cash_receipt_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/document_generator.dart';
import 'package:thehammer_docs/services/document_generator/fire_pump_pdf_generator.dart';
import 'package:thehammer_docs/services/document_generator/price_offer_pdf_generator.dart';
import 'package:thehammer_docs/services/file_service/pdf_file_service.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies({
  AppDatabase? customDatabase,
  PdfFileService? customFileService,
}) async {
  await sl.reset();

  // Core Database & Services
  sl.registerLazySingleton<AppDatabase>(() => customDatabase ?? AppDatabase());
  sl.registerLazySingleton<PdfFileService>(
    () => customFileService ?? PdfFileService(),
  );
  sl.registerLazySingleton<DocumentGenerator<FirePumpRequest>>(
    () => FirePumpPdfGenerator(),
  );
  sl.registerLazySingleton<DocumentGenerator<AuthorizationCertificate>>(
    () => AuthorizationPdfGenerator(),
  );
  sl.registerLazySingleton<DocumentGenerator<PriceOffer>>(
    () => PriceOfferPdfGenerator(),
  );
  sl.registerLazySingleton<DocumentGenerator<CashReceipt>>(
    () => CashReceiptPdfGenerator(),
  );

  // Data Sources
  sl.registerLazySingleton<DocumentHistoryLocalDataSource>(
    () => DocumentHistoryLocalDataSource(sl<AppDatabase>()),
  );
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSource(sl<AppDatabase>()),
  );

  // Repositories
  sl.registerLazySingleton<DocumentHistoryRepository>(
    () => DocumentHistoryRepositoryImpl(
      localDataSource: sl<DocumentHistoryLocalDataSource>(),
      fileService: sl<PdfFileService>(),
    ),
  );
  sl.registerLazySingleton<AccountsRepository>(() => AccountsRepository(sl<AppDatabase>()));
  sl.registerLazySingleton<SettingsRepository>(
    () => SettingsRepositoryImpl(sl<SettingsLocalDataSource>()),
  );
  sl.registerLazySingleton<DocumentPdfService>(
    () => DocumentPdfService(
      firePumpGenerator: sl<DocumentGenerator<FirePumpRequest>>(),
      authorizationGenerator: sl<DocumentGenerator<AuthorizationCertificate>>(),
      priceOfferGenerator: sl<DocumentGenerator<PriceOffer>>(),
      cashReceiptGenerator: sl<DocumentGenerator<CashReceipt>>(),
      fileService: sl<PdfFileService>(),
    ),
  );
  sl.registerLazySingleton<DocumentSuggestionsService>(
    () => DocumentSuggestionsService(sl<DocumentHistoryRepository>()),
  );

  // Cubits
  sl.registerLazySingleton<HomeCubit>(
    () => HomeCubit(sl<DocumentHistoryRepository>()),
  );
  sl.registerLazySingleton<HistoryCubit>(
    () => HistoryCubit(sl<DocumentHistoryRepository>()),
  );
  sl.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(
      sl<SettingsRepository>(),
      fileService: sl<PdfFileService>(),
    ),
  );
  sl.registerFactoryParam<
    AuthorizationFormCubit,
    AuthorizationCertificate?,
    void
  >(
    (initialCertificate, _) => AuthorizationFormCubit(
      pdfGenerator: sl<DocumentGenerator<AuthorizationCertificate>>(),
      settingsRepository: sl<SettingsRepository>(),
      historyRepository: sl<DocumentHistoryRepository>(),
      fileService: sl<PdfFileService>(),
      initialCertificate: initialCertificate,
    ),
  );
  sl.registerFactoryParam<PriceOfferFormCubit, PriceOffer?, void>(
    (initialOffer, _) => PriceOfferFormCubit(
      pdfGenerator: sl<DocumentGenerator<PriceOffer>>(),
      settingsRepository: sl<SettingsRepository>(),
      historyRepository: sl<DocumentHistoryRepository>(),
      fileService: sl<PdfFileService>(),
      initialOffer: initialOffer,
    ),
  );
  sl.registerFactoryParam<CashReceiptFormCubit, CashReceipt?, void>(
    (initialReceipt, _) => CashReceiptFormCubit(
      pdfGenerator: sl<DocumentGenerator<CashReceipt>>(),
      settingsRepository: sl<SettingsRepository>(),
      historyRepository: sl<DocumentHistoryRepository>(),
      fileService: sl<PdfFileService>(),
      initialReceipt: initialReceipt,
    ),
  );
  sl.registerFactoryParam<FirePumpFormCubit, FirePumpRequest?, void>(
    (initialRequest, _) => FirePumpFormCubit(
      pdfGenerator: sl<DocumentGenerator<FirePumpRequest>>(),
      settingsRepository: sl<SettingsRepository>(),
      historyRepository: sl<DocumentHistoryRepository>(),
      fileService: sl<PdfFileService>(),
      initialRequest: initialRequest,
    ),
  );
}
