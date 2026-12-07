import 'package:app/core/database/database.dart';

import 'organization_schema.dart';

/// SQLite schema definition for organization Founder and Employee accounts.
class UserSchema extends TableSchema {
  const UserSchema();

  static const String table = 'users';

  @override
  String get tableName => table;

  @override
  String get createTableSql => '''
    CREATE TABLE $table (
      id TEXT PRIMARY KEY,
      organization_id TEXT NOT NULL,
      name TEXT NOT NULL,
      contact_number TEXT NOT NULL,
      username TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      role TEXT NOT NULL,
      can_manage_vehicles INTEGER NOT NULL DEFAULT 1,
      can_create_bookings INTEGER NOT NULL DEFAULT 1,
      can_update_service_status INTEGER NOT NULL DEFAULT 1,
      can_modify_billing INTEGER NOT NULL DEFAULT 0,
      can_delete_records INTEGER NOT NULL DEFAULT 0,
      can_view_activity_logs INTEGER NOT NULL DEFAULT 0,
      is_active INTEGER NOT NULL DEFAULT 1,
      created_at TEXT NOT NULL,
      FOREIGN KEY (organization_id) REFERENCES ${OrganizationSchema.table}(id) ON DELETE RESTRICT
    )
  ''';

  @override
  List<String> get indexSql => const <String>[
        'CREATE UNIQUE INDEX idx_users_username ON $table (username)',
        'CREATE INDEX idx_users_org ON $table (organization_id)',
      ];
}
