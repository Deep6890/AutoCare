/// Supported application theme presets stored in SharedPreferences.
enum AppThemeOption {
  lime('lime', 'AutoCare Lime'),
  cream('cream', 'Soft Cream'),
  dark('dark', 'Dark Contrast');

  const AppThemeOption(this.storageKey, this.label);

  final String storageKey;
  final String label;

  /// Resolves a stored string key to [AppThemeOption], defaulting to [lime].
  static AppThemeOption fromStorageKey(String? value) {
    for (final AppThemeOption option in AppThemeOption.values) {
      if (option.storageKey == value) {
        return option;
      }
    }
    return AppThemeOption.lime;
  }
}
