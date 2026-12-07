import 'package:sqflite/sqflite.dart';

import 'package:app/core/database/database.dart';
import 'package:app/features/service_booking/data/service_booking_schema.dart';
import 'package:app/features/vehicles/data/vehicle_schema.dart';
import '../models/app_user.dart';
import '../models/organization.dart';
import '../models/user_permissions.dart';
import '../models/user_role.dart';
import 'organization_schema.dart';
import 'user_schema.dart';

/// SQLite repository managing organizations, Founder/employee accounts, and
/// migration of legacy records.
class AuthRepository {
  AuthRepository({DatabaseConnection? connection})
      : _connection = connection ?? DatabaseConnection.instance;

  final DatabaseConnection _connection;

  Future<Database> get _db => _connection.database;

  /// Creates the primary organization and its Founder account atomically, and
  /// associates any pre-existing unowned records with that organization.
  Future<void> createOrganizationWithFounder({
    required Organization organization,
    required AppUser founder,
  }) async {
    final Database db = await _db;
    await db.transaction((Transaction txn) async {
      await txn.insert(
        OrganizationSchema.table,
        organization.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      await txn.insert(
        UserSchema.table,
        founder.toMap(),
        conflictAlgorithm: ConflictAlgorithm.abort,
      );
      await _claimLegacyRecords(
        txn,
        organizationId: organization.id,
        userId: founder.id,
        userName: founder.name,
      );
    });
  }

  Future<void> _claimLegacyRecords(
    Transaction txn, {
    required String organizationId,
    required String userId,
    required String userName,
  }) async {
    await txn.rawUpdate(
      '''
      UPDATE ${VehicleSchema.table}
      SET organization_id = ?,
          created_by_user_id = CASE WHEN created_by_user_id = '' THEN ? ELSE created_by_user_id END,
          created_by_user_name = CASE WHEN created_by_user_name = '' THEN ? ELSE created_by_user_name END
      WHERE organization_id = ''
      ''',
      <Object?>[organizationId, userId, userName],
    );

    await txn.rawUpdate(
      '''
      UPDATE ${ServiceBookingSchema.table}
      SET organization_id = ?,
          created_by_user_id = CASE WHEN created_by_user_id = '' THEN ? ELSE created_by_user_id END,
          created_by_user_name = CASE WHEN created_by_user_name = '' THEN ? ELSE created_by_user_name END
      WHERE organization_id = ''
      ''',
      <Object?>[organizationId, userId, userName],
    );
  }

  /// Returns the registered organization if one exists, or `null`.
  Future<Organization?> getPrimaryOrganization() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      OrganizationSchema.table,
      orderBy: 'created_at ASC',
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Organization.fromMap(rows.first);
  }

  /// Returns an organization by [organizationId], or `null`.
  Future<Organization?> getOrganizationById(String organizationId) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      OrganizationSchema.table,
      where: 'id = ?',
      whereArgs: <Object?>[organizationId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Organization.fromMap(rows.first);
  }

  /// Updates the organization's display name.
  Future<void> updateOrganizationName(
    String organizationId,
    String newName,
  ) async {
    final Database db = await _db;
    await db.update(
      OrganizationSchema.table,
      <String, Object?>{'name': newName},
      where: 'id = ?',
      whereArgs: <Object?>[organizationId],
    );
  }

  /// Checks whether [username] is already registered.
  Future<bool> existsByUsername(String username) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      UserSchema.table,
      columns: const <String>['id'],
      where: 'LOWER(username) = LOWER(?)',
      whereArgs: <Object?>[username],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Inserts a new employee account.
  Future<void> insertUser(AppUser user) async {
    final Database db = await _db;
    await db.insert(
      UserSchema.table,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  /// Updates an employee's role and permissions.
  Future<void> updateEmployeeAccess({
    required String userId,
    required String organizationId,
    required UserRole role,
    required UserPermissions permissions,
    required bool isActive,
  }) async {
    final Database db = await _db;
    await db.update(
      UserSchema.table,
      <String, Object?>{
        'role': role.label,
        ...permissions.toMap(),
        'is_active': isActive ? 1 : 0,
      },
      where: 'id = ? AND organization_id = ? AND role != ?',
      whereArgs: <Object?>[userId, organizationId, UserRole.founder.label],
    );
  }

  /// Finds a user by normalized [username].
  Future<AppUser?> findByUsername(String username) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      UserSchema.table,
      where: 'LOWER(username) = LOWER(?)',
      whereArgs: <Object?>[username],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return AppUser.fromMap(rows.first);
  }

  /// Finds a user by [userId] scoped to [organizationId].
  Future<AppUser?> findById(String userId, String organizationId) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      UserSchema.table,
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[userId, organizationId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return AppUser.fromMap(rows.first);
  }

  /// Lists all non-Founder employees in [organizationId].
  Future<List<AppUser>> getEmployees(String organizationId) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      UserSchema.table,
      where: 'organization_id = ? AND role != ?',
      whereArgs: <Object?>[organizationId, UserRole.founder.label],
      orderBy: 'created_at ASC',
    );
    return rows.map(AppUser.fromMap).toList();
  }
}
