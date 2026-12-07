import 'package:app/core/database/database.dart';

/// Persisted service centre organization record.
class Organization implements DataModel {
  const Organization({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.contactNumber,
    required this.founderUserId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String ownerName;
  final String contactNumber;
  final String founderUserId;
  final String createdAt;

  /// Constructs an [Organization] from a SQLite row map.
  factory Organization.fromMap(Map<String, Object?> map) {
    return Organization(
      id: map['id'] as String,
      name: map['name'] as String,
      ownerName: map['owner_name'] as String,
      contactNumber: map['contact_number'] as String,
      founderUserId: map['founder_user_id'] as String,
      createdAt: map['created_at'] as String,
    );
  }

  @override
  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'owner_name': ownerName,
      'contact_number': contactNumber,
      'founder_user_id': founderUserId,
      'created_at': createdAt,
    };
  }
}
