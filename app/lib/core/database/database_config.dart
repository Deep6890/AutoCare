/// SQLite database configuration constants.
abstract final class DatabaseConfig {
  /// Local SQLite database filename.
  static const String databaseName = 'autocare.db';

  /// Current SQLite schema version.
  static const int databaseVersion = 3;

  /// Whether to reuse a single native database instance per path.
  static const bool singleInstance = true;
}
