import 'package:thehammer_docs/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:thehammer_docs/features/settings/domain/entities/app_settings.dart';
import 'package:thehammer_docs/features/settings/domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._localDataSource);

  final SettingsLocalDataSource _localDataSource;

  @override
  Future<AppSettings> loadSettings() => _localDataSource.loadSettings();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _localDataSource.saveSettings(settings);

  @override
  Future<AppSettings> resetToDefaults() async {
    await _localDataSource.saveSettings(AppSettings.initial);
    return AppSettings.initial;
  }
}

