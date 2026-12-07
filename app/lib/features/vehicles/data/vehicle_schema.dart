import 'package:sqflite/sqflite.dart';

import 'package:app/core/database/database.dart';

/// SQLite schema definition for customer vehicles.
class VehicleSchema extends TableSchema {
  const VehicleSchema();

  static const String table = 'vehicles';

  @override
  String get tableName => table;

  @override
  String get createTableSql => '''
    CREATE TABLE $table (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      organization_id TEXT NOT NULL DEFAULT '',
      created_by_user_id TEXT NOT NULL DEFAULT '',
      created_by_user_name TEXT NOT NULL DEFAULT '',
      customer_name TEXT NOT NULL,
      contact_number TEXT NOT NULL,
      registration_number TEXT NOT NULL,
      brand TEXT NOT NULL,
      model TEXT NOT NULL,
      vehicle_type TEXT NOT NULL,
      fuel_type TEXT NOT NULL,
      created_at TEXT NOT NULL,
      UNIQUE (organization_id, registration_number)
    )
  ''';

  @override
  List<String> get indexSql => const <String>[
        'CREATE UNIQUE INDEX idx_vehicles_org_registration ON $table (organization_id, registration_number)',
        'CREATE INDEX idx_vehicles_org ON $table (organization_id)',
        'CREATE INDEX idx_vehicles_type ON $table (vehicle_type)',
      ];

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE $table ADD COLUMN organization_id TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE $table ADD COLUMN created_by_user_id TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE $table ADD COLUMN created_by_user_name TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_vehicles_org ON $table (organization_id)',
      );
    }
  }
}
