import 'package:sqflite/sqflite.dart';

import 'package:app/features/activity/data/activity_log_schema.dart';
import 'package:app/features/auth/data/organization_schema.dart';
import 'package:app/features/auth/data/user_schema.dart';
import 'package:app/features/service_booking/data/service_booking_item_schema.dart';
import 'package:app/features/service_booking/data/service_booking_schema.dart';
import 'package:app/features/vehicles/data/vehicle_schema.dart';

import 'table_schema.dart';

/// Central SQLite schema registry coordinating feature table creation and migrations.
abstract final class DatabaseSchema {
  /// Registered feature table schemas in dependency order.
  static const List<TableSchema> tables = <TableSchema>[
    OrganizationSchema(),
    UserSchema(),
    VehicleSchema(),
    ServiceBookingSchema(),
    ServiceBookingItemSchema(),
    ActivityLogSchema(),
  ];

  /// Creates all registered tables and their indexes.
  static Future<void> createAll(Database db) async {
    for (final TableSchema table in tables) {
      await db.execute(table.createTableSql);
      for (final String sql in table.indexSql) {
        await db.execute(sql);
      }
    }
  }

  /// Runs schema migrations across all registered tables.
  static Future<void> upgradeAll(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 3) {
      const List<TableSchema> newInV3 = <TableSchema>[
        OrganizationSchema(),
        UserSchema(),
        ActivityLogSchema(),
      ];
      for (final TableSchema table in newInV3) {
        await db.execute(table.createTableSql);
        for (final String sql in table.indexSql) {
          await db.execute(sql);
        }
      }
    }

    for (final TableSchema table in tables) {
      await table.onUpgrade(db, oldVersion, newVersion);
    }
  }
}
