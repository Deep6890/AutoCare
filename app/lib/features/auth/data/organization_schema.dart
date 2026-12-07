import 'package:app/core/database/database.dart';

/// SQLite schema definition for service centre organizations.
class OrganizationSchema extends TableSchema {
  const OrganizationSchema();

  static const String table = 'organizations';

  @override
  String get tableName => table;

  @override
  String get createTableSql => '''
    CREATE TABLE $table (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      owner_name TEXT NOT NULL,
      contact_number TEXT NOT NULL,
      founder_user_id TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''';
}
