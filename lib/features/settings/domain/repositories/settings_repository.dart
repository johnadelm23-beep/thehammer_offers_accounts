import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';

abstract class SettingsRepository {
  Future<AppSettings> loadSettings();
  Future<void> saveSettings(AppSettings settings);
  Future<AppSettings> resetToDefaults();
}

