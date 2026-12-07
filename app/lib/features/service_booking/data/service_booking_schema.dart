import 'package:sqflite/sqflite.dart';

import 'package:app/core/database/database.dart';
import 'package:app/features/vehicles/data/vehicle_schema.dart';

/// SQLite schema definition for service bookings and billing totals.
class ServiceBookingSchema extends TableSchema {
  const ServiceBookingSchema();

  static const String table = 'service_bookings';

  @override
  String get tableName => table;

  @override
  String get createTableSql => '''
    CREATE TABLE $table (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      organization_id TEXT NOT NULL DEFAULT '',
      created_by_user_id TEXT NOT NULL DEFAULT '',
      created_by_user_name TEXT NOT NULL DEFAULT '',
      vehicle_id INTEGER NOT NULL,
      vehicle_number TEXT NOT NULL,
      customer_name TEXT NOT NULL DEFAULT '',
      vehicle_type TEXT NOT NULL,
      booking_date TEXT NOT NULL,
      expected_delivery_date TEXT NOT NULL,
      completed_at TEXT,
      service_charges REAL NOT NULL,
      spare_parts_charges REAL NOT NULL,
      subtotal REAL NOT NULL,
      discount_amount REAL NOT NULL,
      amount_after_discount REAL NOT NULL,
      gst_amount REAL NOT NULL,
      total_amount REAL NOT NULL,
      is_amount_adjusted INTEGER NOT NULL DEFAULT 0,
      payment_status TEXT NOT NULL,
      service_status TEXT NOT NULL,
      created_at TEXT NOT NULL,
      FOREIGN KEY (vehicle_id) REFERENCES ${VehicleSchema.table}(id) ON DELETE RESTRICT
    )
  ''';

  @override
  List<String> get indexSql => const <String>[
        'CREATE INDEX idx_bookings_org ON $table (organization_id)',
        'CREATE INDEX idx_bookings_vehicle ON $table (vehicle_id)',
        'CREATE INDEX idx_bookings_vehicle_number ON $table (vehicle_number)',
        'CREATE INDEX idx_bookings_statuses ON $table (organization_id, service_status, payment_status)',
      ];

  @override
  Future<void> onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE $table ADD COLUMN customer_name TEXT NOT NULL DEFAULT ''",
      );
      await db.execute('ALTER TABLE $table ADD COLUMN completed_at TEXT');
      await db.execute(
        'ALTER TABLE $table ADD COLUMN is_amount_adjusted INTEGER NOT NULL DEFAULT 0',
      );
      await db.execute('''
        UPDATE $table
        SET customer_name = COALESCE(
          (SELECT customer_name FROM ${VehicleSchema.table} WHERE ${VehicleSchema.table}.id = $table.vehicle_id),
          ''
        )
      ''');
    }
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
        'CREATE INDEX IF NOT EXISTS idx_bookings_org ON $table (organization_id)',
      );
    }
  }
}
