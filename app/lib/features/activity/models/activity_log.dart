import 'package:app/core/database/database.dart';

/// Immutable audit record capturing which user performed an action.
class ActivityLog implements DataModel {
  const ActivityLog({
    required this.id,
    required this.organizationId,
    required this.userId,
    required this.userName,
    required this.userRole,
    this.vehicleId,
    this.bookingId,
    required this.actionType,
    this.previousValue,
    this.newValue,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String userId;
  final String userName;
  final String userRole;
  final int? vehicleId;
  final int? bookingId;
  final String actionType;
  final String? previousValue;
  final String? newValue;
  final String createdAt;

  /// Constructs an [ActivityLog] from a SQLite row map.
  factory ActivityLog.fromMap(Map<String, Object?> map) {
    return ActivityLog(
      id: map['id'] as String,
      organizationId: map['organization_id'] as String,
      userId: map['user_id'] as String,
      userName: map['user_name'] as String,
      userRole: map['user_role'] as String,
      vehicleId: map['vehicle_id'] as int?,
      bookingId: map['booking_id'] as int?,
      actionType: map['action_type'] as String,
      previousValue: map['previous_value'] as String?,
      newValue: map['new_value'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  @override
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'organization_id': organizationId,
      'user_id': userId,
      'user_name': userName,
      'user_role': userRole,
      'vehicle_id': vehicleId,
      'booking_id': bookingId,
      'action_type': actionType,
      'previous_value': previousValue,
      'new_value': newValue,
      'created_at': createdAt,
    };
  }
}
