import 'package:sqflite/sqflite.dart';

import 'package:app/core/database/database.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import 'vehicle_schema.dart';

/// SQLite repository for organization-scoped CRUD and query operations on `vehicles`.
class VehicleRepository {
  VehicleRepository({DatabaseConnection? connection})
      : _connection = connection ?? DatabaseConnection.instance;

  final DatabaseConnection _connection;

  Future<Database> get _db => _connection.database;

  /// Inserts a new [Vehicle] and returns the persisted copy with its generated id.
  Future<Vehicle> insert(Vehicle vehicle) async {
    final Database db = await _db;
    final int id = await db.insert(
      VehicleSchema.table,
      vehicle.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return vehicle.copyWith(id: id);
  }

  /// Updates an existing [Vehicle] scoped to its organization.
  Future<int> update(Vehicle vehicle) async {
    final Database db = await _db;
    return db.update(
      VehicleSchema.table,
      vehicle.toMap(),
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[vehicle.id, vehicle.organizationId],
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Deletes a vehicle by [id] scoped to [organizationId].
  Future<int> delete(int id, {required String organizationId}) async {
    final Database db = await _db;
    return db.delete(
      VehicleSchema.table,
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[id, organizationId],
    );
  }

  /// Returns all registered vehicles in [organizationId] ordered newest first.
  Future<List<Vehicle>> getAll({
    required String organizationId,
    String searchQuery = '',
    VehicleType? vehicleType,
  }) async {
    final Database db = await _db;
    final List<String> whereClauses = <String>['organization_id = ?'];
    final List<Object?> whereArgs = <Object?>[organizationId];

    final String trimmed = searchQuery.trim();
    if (trimmed.isNotEmpty) {
      whereClauses.add(
        '(LOWER(customer_name) LIKE ? OR LOWER(registration_number) LIKE ? OR LOWER(brand) LIKE ? OR LOWER(model) LIKE ?)',
      );
      final String pattern = '%${trimmed.toLowerCase()}%';
      whereArgs.add(pattern);
      whereArgs.add(pattern);
      whereArgs.add(pattern);
      whereArgs.add(pattern);
    }

    if (vehicleType != null) {
      whereClauses.add('vehicle_type = ?');
      whereArgs.add(vehicleType.label);
    }

    final List<Map<String, Object?>> rows = await db.query(
      VehicleSchema.table,
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'id DESC',
    );

    return rows.map(Vehicle.fromMap).toList();
  }

  /// Returns a vehicle by [id] within [organizationId], or `null` if not found.
  Future<Vehicle?> getById(int id, {required String organizationId}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      VehicleSchema.table,
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[id, organizationId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Vehicle.fromMap(rows.first);
  }

  /// Checks whether [registrationNumber] already exists in [organizationId].
  Future<bool> existsByRegistration(
    String registrationNumber, {
    required String organizationId,
    int? excludeId,
  }) async {
    final Database db = await _db;
    final String where = excludeId == null
        ? 'organization_id = ? AND UPPER(registration_number) = UPPER(?)'
        : 'organization_id = ? AND UPPER(registration_number) = UPPER(?) AND id != ?';
    final List<Object?> args = excludeId == null
        ? <Object?>[organizationId, registrationNumber]
        : <Object?>[organizationId, registrationNumber, excludeId];

    final List<Map<String, Object?>> rows = await db.query(
      VehicleSchema.table,
      columns: const <String>['id'],
      where: where,
      whereArgs: args,
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Counts service bookings associated with [vehicleId] in [organizationId].
  Future<int> countAssociatedBookings(
    int vehicleId, {
    required String organizationId,
  }) async {
    final Database db = await _db;
    final List<Map<String, Object?>> result = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM service_bookings WHERE vehicle_id = ? AND organization_id = ?',
      <Object?>[vehicleId, organizationId],
    );
    return (result.first['cnt'] as int?) ?? 0;
  }

  /// Returns the total number of registered vehicles in [organizationId].
  Future<int> countAll({required String organizationId}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> result = await db.rawQuery(
      'SELECT COUNT(*) AS cnt FROM ${VehicleSchema.table} WHERE organization_id = ?',
      <Object?>[organizationId],
    );
    return (result.first['cnt'] as int?) ?? 0;
  }
}
