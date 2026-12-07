import 'package:app/core/database/database.dart';
import 'package:app/features/auth/data/organization_schema.dart';

/// SQLite schema definition for organization and booking-level activity logs.
class ActivityLogSchema extends TableSchema {
  const ActivityLogSchema();

  static const String table = 'activity_logs';

  @override
  String get tableName => table;

  @override
  String get createTableSql => '''
    CREATE TABLE $table (
      id TEXT PRIMARY KEY,
      organization_id TEXT NOT NULL,
      user_id TEXT NOT NULL,
      user_name TEXT NOT NULL,
      user_role TEXT NOT NULL,
      vehicle_id INTEGER,
      booking_id INTEGER,
      action_type TEXT NOT NULL,
      previous_value TEXT,
      new_value TEXT,
      created_at TEXT NOT NULL,
      FOREIGN KEY (organization_id) REFERENCES ${OrganizationSchema.table}(id) ON DELETE RESTRICT
    )
  ''';

  @override
  List<String> get indexSql => const <String>[
        'CREATE INDEX idx_activity_org_time ON $table (organization_id, created_at DESC)',
        'CREATE INDEX idx_activity_booking ON $table (organization_id, booking_id, created_at ASC)',
        'CREATE INDEX idx_activity_vehicle ON $table (organization_id, vehicle_id, created_at DESC)',
      ];
}
