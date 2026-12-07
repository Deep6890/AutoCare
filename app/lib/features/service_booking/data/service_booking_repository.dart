import 'package:sqflite/sqflite.dart';

import 'package:app/core/database/database.dart';
import '../models/payment_status.dart';
import '../models/service_booking.dart';
import '../models/service_booking_item.dart';
import '../models/service_status.dart';
import 'service_booking_item_schema.dart';
import 'service_booking_schema.dart';

/// Organization-scoped SQLite repository for `service_bookings` and
/// `service_booking_items`.
class ServiceBookingRepository {
  ServiceBookingRepository({DatabaseConnection? connection})
      : _connection = connection ?? DatabaseConnection.instance;

  final DatabaseConnection _connection;

  Future<Database> get _db => _connection.database;

  /// Persists a [ServiceBooking] and its historical [ServiceBookingItem] rows atomically.
  Future<ServiceBooking> insertBooking(ServiceBooking booking) async {
    final Database db = await _db;
    return db.transaction((Transaction txn) async {
      final int bookingId = await txn.insert(
        ServiceBookingSchema.table,
        booking.toMap(),
      );

      final List<ServiceBookingItem> savedItems = <ServiceBookingItem>[];
      for (final ServiceBookingItem item in booking.items) {
        final ServiceBookingItem withParent = item.copyWith(bookingId: bookingId);
        final int itemId = await txn.insert(
          ServiceBookingItemSchema.table,
          withParent.toMap(),
        );
        savedItems.add(withParent.copyWith(id: itemId));
      }

      return booking.copyWith(id: bookingId, items: savedItems);
    });
  }

  /// Checks whether [vehicleId] currently has an active booking in [organizationId].
  Future<bool> hasActiveBookingForVehicle(
    int vehicleId, {
    required String organizationId,
  }) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      ServiceBookingSchema.table,
      columns: const <String>['id'],
      where: 'organization_id = ? AND vehicle_id = ? AND service_status != ?',
      whereArgs: <Object?>[
        organizationId,
        vehicleId,
        ServiceStatus.delivered.label,
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  /// Returns all vehicle IDs in [organizationId] with an active booking.
  Future<Set<int>> getActiveVehicleIds({required String organizationId}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      ServiceBookingSchema.table,
      distinct: true,
      columns: const <String>['vehicle_id'],
      where: 'organization_id = ? AND service_status != ?',
      whereArgs: <Object?>[organizationId, ServiceStatus.delivered.label],
    );
    return rows.map((Map<String, Object?> r) => r['vehicle_id'] as int).toSet();
  }

  /// Returns a single booking by [bookingId] within [organizationId].
  Future<ServiceBooking?> getById(
    int bookingId, {
    required String organizationId,
  }) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query(
      ServiceBookingSchema.table,
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[bookingId, organizationId],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    final List<Map<String, Object?>> itemRows = await db.query(
      ServiceBookingItemSchema.table,
      where: 'booking_id = ?',
      whereArgs: <Object?>[bookingId],
      orderBy: 'id ASC',
    );
    return ServiceBooking.fromMap(
      rows.first,
      items: itemRows.map(ServiceBookingItem.fromMap).toList(),
    );
  }

  /// Queries organization-scoped service bookings with optional filters.
  Future<List<ServiceBooking>> getBookings({
    required String organizationId,
    String searchVehicleNumber = '',
    ServiceStatus? serviceStatus,
    PaymentStatus? paymentStatus,
    int? vehicleId,
    bool? isCompleted,
  }) async {
    final Database db = await _db;
    final List<String> whereClauses = <String>['organization_id = ?'];
    final List<Object?> whereArgs = <Object?>[organizationId];

    final String trimmed = searchVehicleNumber.trim();
    if (trimmed.isNotEmpty) {
      whereClauses.add('LOWER(vehicle_number) LIKE ?');
      whereArgs.add('%${trimmed.toLowerCase()}%');
    }

    if (serviceStatus != null) {
      whereClauses.add('service_status = ?');
      whereArgs.add(serviceStatus.label);
    } else if (isCompleted == true) {
      whereClauses.add('service_status = ?');
      whereArgs.add(ServiceStatus.delivered.label);
    } else if (isCompleted == false) {
      whereClauses.add('service_status != ?');
      whereArgs.add(ServiceStatus.delivered.label);
    }

    if (paymentStatus != null) {
      whereClauses.add('payment_status = ?');
      whereArgs.add(paymentStatus.label);
    }

    if (vehicleId != null) {
      whereClauses.add('vehicle_id = ?');
      whereArgs.add(vehicleId);
    }

    final List<Map<String, Object?>> bookingRows = await db.query(
      ServiceBookingSchema.table,
      where: whereClauses.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'id DESC',
    );

    if (bookingRows.isEmpty) {
      return const <ServiceBooking>[];
    }

    final List<int> bookingIds =
        bookingRows.map((Map<String, Object?> r) => r['id'] as int).toList();
    final String placeholders =
        List<String>.filled(bookingIds.length, '?').join(', ');
    final List<Map<String, Object?>> itemRows = await db.query(
      ServiceBookingItemSchema.table,
      where: 'booking_id IN ($placeholders)',
      whereArgs: bookingIds,
      orderBy: 'id ASC',
    );

    final Map<int, List<ServiceBookingItem>> itemsByBooking =
        <int, List<ServiceBookingItem>>{};
    for (final Map<String, Object?> row in itemRows) {
      final ServiceBookingItem item = ServiceBookingItem.fromMap(row);
      final int parentId = item.bookingId!;
      itemsByBooking.putIfAbsent(parentId, () => <ServiceBookingItem>[]).add(item);
    }

    return bookingRows.map((Map<String, Object?> row) {
      final int id = row['id'] as int;
      return ServiceBooking.fromMap(
        row,
        items: itemsByBooking[id] ?? const <ServiceBookingItem>[],
      );
    }).toList();
  }

  /// Updates only `service_status` (and `completed_at` when delivered), leaving
  /// payment status untouched.
  Future<void> updateServiceStatus(
    int bookingId,
    ServiceStatus status, {
    required String organizationId,
    String? completedAt,
  }) async {
    final Database db = await _db;
    final String? resolvedCompletedAt = status == ServiceStatus.delivered
        ? (completedAt ?? _todayIsoDate())
        : null;

    await db.update(
      ServiceBookingSchema.table,
      <String, Object?>{
        'service_status': status.label,
        'completed_at': resolvedCompletedAt,
      },
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[bookingId, organizationId],
    );
  }

  /// Updates only `payment_status` for booking [bookingId], leaving service status untouched.
  Future<void> updatePaymentStatus(
    int bookingId,
    PaymentStatus status, {
    required String organizationId,
  }) async {
    final Database db = await _db;
    await db.update(
      ServiceBookingSchema.table,
      <String, Object?>{'payment_status': status.label},
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[bookingId, organizationId],
    );
  }

  /// Updates the confirmed final bill amount for [bookingId].
  Future<void> updateTotalAmount(
    int bookingId,
    double totalAmount, {
    required String organizationId,
  }) async {
    final Database db = await _db;
    await db.update(
      ServiceBookingSchema.table,
      <String, Object?>{
        'total_amount': totalAmount,
        'is_amount_adjusted': 1,
      },
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[bookingId, organizationId],
    );
  }

  /// Explicitly deletes a booking record by [bookingId] within [organizationId].
  Future<void> deleteBooking(
    int bookingId, {
    required String organizationId,
  }) async {
    final Database db = await _db;
    await db.delete(
      ServiceBookingSchema.table,
      where: 'id = ? AND organization_id = ?',
      whereArgs: <Object?>[bookingId, organizationId],
    );
  }

  /// Returns organization-scoped service request counts and collected revenue.
  Future<({int total, int pending, int completed, double revenue})>
      getDashboardAggregates({required String organizationId}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT
        COUNT(*) AS total_requests,
        SUM(CASE WHEN service_status != ? THEN 1 ELSE 0 END) AS pending_requests,
        SUM(CASE WHEN service_status = ? THEN 1 ELSE 0 END) AS completed_requests,
        COALESCE(SUM(CASE WHEN payment_status = ? THEN total_amount ELSE 0 END), 0) AS total_revenue
      FROM ${ServiceBookingSchema.table}
      WHERE organization_id = ?
    ''', <Object?>[
      ServiceStatus.delivered.label,
      ServiceStatus.delivered.label,
      PaymentStatus.paid.label,
      organizationId,
    ]);

    final Map<String, Object?> row = rows.first;
    return (
      total: (row['total_requests'] as int?) ?? 0,
      pending: (row['pending_requests'] as int?) ?? 0,
      completed: (row['completed_requests'] as int?) ?? 0,
      revenue: ((row['total_revenue'] as num?) ?? 0).toDouble(),
    );
  }

  String _todayIsoDate() {
    final DateTime now = DateTime.now();
    final String month = now.month.toString().padLeft(2, '0');
    final String day = now.day.toString().padLeft(2, '0');
    return '${now.year}-$month-$day';
  }
}
