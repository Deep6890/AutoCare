import 'package:flutter/foundation.dart';

import '../data/settings_repository.dart';
import '../models/app_settings.dart';
import '../models/app_theme_option.dart';

/// Observable settings controller managing persistence via [SettingsRepository].
class SettingsService extends ChangeNotifier {
  SettingsService({SettingsRepository? repository})
      : _repository = repository ?? SettingsRepository();

  final SettingsRepository _repository;

  AppSettings _settings = AppSettings.defaults;
  bool _loaded = false;

  /// Current active application settings.
  AppSettings get settings => _settings;

  /// Whether settings have been restored from SharedPreferences.
  bool get isLoaded => _loaded;

  /// Restores saved preferences on startup.
  Future<void> load() async {
    _settings = await _repository.load();
    _loaded = true;
    notifyListeners();
  }

  /// Updates service centre and administrator names after validation.
  Future<void> updateProfile({
    required String serviceCentreName,
    required String administratorName,
  }) async {
    final String trimmedCentre = serviceCentreName.trim();
    final String trimmedAdmin = administratorName.trim();
    if (trimmedCentre.isEmpty) {
      throw ArgumentError('Service centre name cannot be empty.');
    }
    if (trimmedAdmin.isEmpty) {
      throw ArgumentError('Administrator name cannot be empty.');
    }

    _settings = _settings.copyWith(
      serviceCentreName: trimmedCentre,
      administratorName: trimmedAdmin,
    );
    await _repository.save(_settings);
    notifyListeners();
  }

  /// Updates and persists the preferred application theme.
  Future<void> updateTheme(AppThemeOption option) async {
    _settings = _settings.copyWith(themeOption: option);
    await _repository.save(_settings);
    notifyListeners();
  }

  /// Updates and persists the last selected vehicle-type filter.
  Future<void> updateLastVehicleTypeFilter(String filterLabel) async {
    _settings = _settings.copyWith(lastVehicleTypeFilter: filterLabel);
    await _repository.save(_settings);
    notifyListeners();
  }
}
