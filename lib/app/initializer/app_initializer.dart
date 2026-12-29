import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:thehammer_docs/core/database/app_database.dart';
import 'package:thehammer_docs/core/di/injection_container.dart';
import 'package:thehammer_docs/features/documents_history/presentation/cubit/history_cubit.dart';
import 'package:thehammer_docs/features/home/presentation/cubit/home_cubit.dart';
import 'package:thehammer_docs/features/settings/presentation/cubit/settings_cubit.dart';

class AppInitializer {
  AppInitializer._();

  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('ar');
    await configureDependencies();
    // Ensure database is initialized and seeded before first screen reads.
    await sl<AppDatabase>().database;
    await Future.wait([
      sl<HomeCubit>().loadDashboard(),
      sl<HistoryCubit>().loadDocuments(),
      sl<SettingsCubit>().loadSettings(),
    ]);
  }
}

