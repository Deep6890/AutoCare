import 'user_role.dart';

/// Role-based and Founder-configurable operational permissions for a user.
class UserPermissions {
  const UserPermissions({
    required this.canManageVehicles,
    required this.canCreateBookings,
    required this.canUpdateServiceStatus,
    required this.canModifyBilling,
    required this.canDeleteRecords,
    required this.canViewActivityLogs,
  });

  final bool canManageVehicles;
  final bool canCreateBookings;
  final bool canUpdateServiceStatus;
  final bool canModifyBilling;
  final bool canDeleteRecords;
  final bool canViewActivityLogs;

  /// Unrestricted permissions for the organization Founder.
  static const UserPermissions founderAll = UserPermissions(
    canManageVehicles: true,
    canCreateBookings: true,
    canUpdateServiceStatus: true,
    canModifyBilling: true,
    canDeleteRecords: true,
    canViewActivityLogs: true,
  );

  /// Default permission template for a given [role].
  factory UserPermissions.forRole(UserRole role) {
    return switch (role) {
      UserRole.founder => founderAll,
      UserRole.administrator => const UserPermissions(
          canManageVehicles: true,
          canCreateBookings: true,
          canUpdateServiceStatus: true,
          canModifyBilling: true,
          canDeleteRecords: false,
          canViewActivityLogs: true,
        ),
      UserRole.mechanic => const UserPermissions(
          canManageVehicles: true,
          canCreateBookings: true,
          canUpdateServiceStatus: true,
          canModifyBilling: false,
          canDeleteRecords: false,
          canViewActivityLogs: false,
        ),
    };
  }

  /// Constructs [UserPermissions] from SQLite integer columns.
  factory UserPermissions.fromMap(Map<String, Object?> map) {
    return UserPermissions(
      canManageVehicles: ((map['can_manage_vehicles'] as int?) ?? 1) == 1,
      canCreateBookings: ((map['can_create_bookings'] as int?) ?? 1) == 1,
      canUpdateServiceStatus:
          ((map['can_update_service_status'] as int?) ?? 1) == 1,
      canModifyBilling: ((map['can_modify_billing'] as int?) ?? 0) == 1,
      canDeleteRecords: ((map['can_delete_records'] as int?) ?? 0) == 1,
      canViewActivityLogs: ((map['can_view_activity_logs'] as int?) ?? 0) == 1,
    );
  }

  /// Returns a copy with updated permission flags.
  UserPermissions copyWith({
    bool? canManageVehicles,
    bool? canCreateBookings,
    bool? canUpdateServiceStatus,
    bool? canModifyBilling,
    bool? canDeleteRecords,
    bool? canViewActivityLogs,
  }) {
    return UserPermissions(
      canManageVehicles: canManageVehicles ?? this.canManageVehicles,
      canCreateBookings: canCreateBookings ?? this.canCreateBookings,
      canUpdateServiceStatus:
          canUpdateServiceStatus ?? this.canUpdateServiceStatus,
      canModifyBilling: canModifyBilling ?? this.canModifyBilling,
      canDeleteRecords: canDeleteRecords ?? this.canDeleteRecords,
      canViewActivityLogs: canViewActivityLogs ?? this.canViewActivityLogs,
    );
  }

  /// Serializes permission flags as SQLite integers.
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'can_manage_vehicles': canManageVehicles ? 1 : 0,
      'can_create_bookings': canCreateBookings ? 1 : 0,
      'can_update_service_status': canUpdateServiceStatus ? 1 : 0,
      'can_modify_billing': canModifyBilling ? 1 : 0,
      'can_delete_records': canDeleteRecords ? 1 : 0,
      'can_view_activity_logs': canViewActivityLogs ? 1 : 0,
    };
  }
}
