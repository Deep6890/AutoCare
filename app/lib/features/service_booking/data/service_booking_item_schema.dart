import 'package:app/core/database/database.dart';

import 'service_booking_schema.dart';

/// SQLite schema definition for historical service line items per booking.
class ServiceBookingItemSchema extends TableSchema {
  const ServiceBookingItemSchema();

  static const String table = 'service_booking_items';

  @override
  String get tableName => table;

  @override
  String get createTableSql => '''
    CREATE TABLE $table (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      booking_id INTEGER NOT NULL,
      service_code TEXT NOT NULL,
      service_name TEXT NOT NULL,
      unit_price REAL NOT NULL,
      FOREIGN KEY (booking_id) REFERENCES ${ServiceBookingSchema.table}(id) ON DELETE CASCADE
    )
  ''';

  @override
  List<String> get indexSql => const <String>[
        'CREATE INDEX idx_booking_items_booking ON $table (booking_id)',
      ];
}
