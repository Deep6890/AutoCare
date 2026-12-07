import 'package:app/core/database/database.dart';

import 'user_permissions.dart';
import 'user_role.dart';

/// Persisted Founder or Employee user account belonging to an [Organization].
class AppUser implements DataModel {
  const AppUser({
    required this.id,
    required this.organizationId,
    required this.name,
    required this.contactNumber,
    required this.username,
    required this.passwordHash,
    required this.role,
    required this.permissions,
    this.isActive = true,
    required this.createdAt,
  });

  final String id;
  final String organizationId;
  final String name;
  final String contactNumber;
  final String username;
  final String passwordHash;
  final UserRole role;
  final UserPermissions permissions;
  final bool isActive;
  final String createdAt;

  /// Whether this user is the organization's Founder.
  bool get isFounder => role == UserRole.founder;

  /// Whether this user is allowed to manage organization employee accounts.
  bool get canManageEmployees => isFounder;

  /// Constructs an [AppUser] from a SQLite row map.
  factory AppUser.fromMap(Map<String, Object?> map) {
    final UserRole parsedRole = UserRole.fromLabel(map['role'] as String);
    return AppUser(
      id: map['id'] as String,
      organizationId: map['organization_id'] as String,
      name: map['name'] as String,
      contactNumber: map['contact_number'] as String,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String,
      role: parsedRole,
      permissions: parsedRole == UserRole.founder
          ? UserPermissions.founderAll
          : UserPermissions.fromMap(map),
      isActive: ((map['is_active'] as int?) ?? 1) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  /// Returns a copy with updated fields.
  AppUser copyWith({
    String? name,
    String? contactNumber,
    UserRole? role,
    UserPermissions? permissions,
    bool? isActive,
  }) {
    return AppUser(
      id: id,
      organizationId: organizationId,
      name: name ?? this.name,
      contactNumber: contactNumber ?? this.contactNumber,
      username: username,
      passwordHash: passwordHash,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
    );
  }

  @override
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'organization_id': organizationId,
      'name': name,
      'contact_number': contactNumber,
      'username': username,
      'password_hash': passwordHash,
      'role': role.label,
      ...permissions.toMap(),
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt,
    };
  }
}
