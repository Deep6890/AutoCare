import 'package:sqflite/sqflite.dart';

import 'package:app/core/database/database.dart';
import '../models/activity_log.dart';
import 'activity_log_schema.dart';

/// SQLite repository for append-only organization and booking activity logs.
class ActivityRepository {
  ActivityRepository({DatabaseConnection? connection})
      : _connection = connection ?? DatabaseConnection.instance;

  final DatabaseConnection _connection;

  Future<Database> get _db => _connection.database;

  /// Appends a new [ActivityLog] entry.
  Future<void> insert(ActivityLog log) async {
    final Database db = await _db;
    await db.insert(
      ActivityLogSchema.table,
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Queries organization-wide activity logs newest first.
  Future<List<ActivityLog>> getByOrganization(
    String organizationId, {
    int limit = 100,
  }) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      ActivityLogSchema.table,
      where: 'organization_id = ?',
      whereArgs: <Object?>[organizationId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(ActivityLog.fromMap).toList();
  }

  /// Queries chronological activity logs linked to [bookingId] in [organizationId].
  Future<List<ActivityLog>> getByBooking({
    required String organizationId,
    required int bookingId,
  }) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      ActivityLogSchema.table,
      where: 'organization_id = ? AND booking_id = ?',
      whereArgs: <Object?>[organizationId, bookingId],
      orderBy: 'created_at ASC',
    );
    return rows.map(ActivityLog.fromMap).toList();
  }
}
