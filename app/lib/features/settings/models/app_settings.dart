import 'app_theme_option.dart';

/// Persisted application preferences backed by SharedPreferences.
class AppSettings {
  const AppSettings({
    required this.serviceCentreName,
    required this.administratorName,
    required this.themeOption,
    required this.lastVehicleTypeFilter,
  });

  static const String allVehicleTypesFilter = 'All';

  static const AppSettings defaults = AppSettings(
    serviceCentreName: 'AutoCare Service Centre',
    administratorName: 'Administrator',
    themeOption: AppThemeOption.lime,
    lastVehicleTypeFilter: allVehicleTypesFilter,
  );

  final String serviceCentreName;
  final String administratorName;
  final AppThemeOption themeOption;
  final String lastVehicleTypeFilter;

  /// Returns a copy with updated preferences.
  AppSettings copyWith({
    String? serviceCentreName,
    String? administratorName,
    AppThemeOption? themeOption,
    String? lastVehicleTypeFilter,
  }) {
    return AppSettings(
      serviceCentreName: serviceCentreName ?? this.serviceCentreName,
      administratorName: administratorName ?? this.administratorName,
      themeOption: themeOption ?? this.themeOption,
      lastVehicleTypeFilter:
          lastVehicleTypeFilter ?? this.lastVehicleTypeFilter,
    );
  }
}
