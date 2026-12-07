import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/app_theme_option.dart';

/// SharedPreferences persistence repository for application preferences.
class SettingsRepository {
  static const String _keyServiceCentreName = 'service_centre_name';
  static const String _keyAdministratorName = 'administrator_name';
  static const String _keyPreferredTheme = 'preferred_theme';
  static const String _keyLastVehicleTypeFilter = 'last_vehicle_type_filter';

  /// Loads persisted settings or falls back to [AppSettings.defaults].
  Future<AppSettings> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? centre = prefs.getString(_keyServiceCentreName);
    final String? admin = prefs.getString(_keyAdministratorName);
    final String? themeKey = prefs.getString(_keyPreferredTheme);
    final String? vehicleFilter = prefs.getString(_keyLastVehicleTypeFilter);

    return AppSettings(
      serviceCentreName: (centre != null && centre.trim().isNotEmpty)
          ? centre
          : AppSettings.defaults.serviceCentreName,
      administratorName: (admin != null && admin.trim().isNotEmpty)
          ? admin
          : AppSettings.defaults.administratorName,
      themeOption: AppThemeOption.fromStorageKey(themeKey),
      lastVehicleTypeFilter:
          (vehicleFilter != null && vehicleFilter.trim().isNotEmpty)
              ? vehicleFilter
              : AppSettings.defaults.lastVehicleTypeFilter,
    );
  }

  /// Persists all four application preferences atomically.
  Future<void> save(AppSettings settings) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await Future.wait<bool>(<Future<bool>>[
      prefs.setString(_keyServiceCentreName, settings.serviceCentreName),
      prefs.setString(_keyAdministratorName, settings.administratorName),
      prefs.setString(_keyPreferredTheme, settings.themeOption.storageKey),
      prefs.setString(
        _keyLastVehicleTypeFilter,
        settings.lastVehicleTypeFilter,
      ),
    ]);
  }
}
