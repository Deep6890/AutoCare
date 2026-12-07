import 'package:app/core/database/database.dart';

import 'fuel_type.dart';
import 'vehicle_type.dart';

/// Persisted customer vehicle record scoped to an organization.
class Vehicle implements DataModel {
  const Vehicle({
    this.id,
    this.organizationId = '',
    this.createdByUserId = '',
    this.createdByUserName = '',
    required this.customerName,
    required this.contactNumber,
    required this.registrationNumber,
    required this.brand,
    required this.model,
    required this.vehicleType,
    required this.fuelType,
    required this.createdAt,
  });

  final int? id;
  final String organizationId;
  final String createdByUserId;
  final String createdByUserName;
  final String customerName;
  final String contactNumber;
  final String registrationNumber;
  final String brand;
  final String model;
  final VehicleType vehicleType;
  final FuelType fuelType;
  final String createdAt;

  /// Constructs a [Vehicle] from a SQLite row map.
  factory Vehicle.fromMap(Map<String, Object?> map) {
    return Vehicle(
      id: map['id'] as int?,
      organizationId: (map['organization_id'] as String?) ?? '',
      createdByUserId: (map['created_by_user_id'] as String?) ?? '',
      createdByUserName: (map['created_by_user_name'] as String?) ?? '',
      customerName: map['customer_name'] as String,
      contactNumber: map['contact_number'] as String,
      registrationNumber: map['registration_number'] as String,
      brand: map['brand'] as String,
      model: map['model'] as String,
      vehicleType: VehicleType.fromLabel(map['vehicle_type'] as String),
      fuelType: FuelType.fromLabel(map['fuel_type'] as String),
      createdAt: map['created_at'] as String,
    );
  }

  /// Returns a copy with updated fields.
  Vehicle copyWith({
    int? id,
    String? organizationId,
    String? createdByUserId,
    String? createdByUserName,
    String? customerName,
    String? contactNumber,
    String? registrationNumber,
    String? brand,
    String? model,
    VehicleType? vehicleType,
    FuelType? fuelType,
    String? createdAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdByUserName: createdByUserName ?? this.createdByUserName,
      customerName: customerName ?? this.customerName,
      contactNumber: contactNumber ?? this.contactNumber,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      vehicleType: vehicleType ?? this.vehicleType,
      fuelType: fuelType ?? this.fuelType,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'organization_id': organizationId,
      'created_by_user_id': createdByUserId,
      'created_by_user_name': createdByUserName,
      'customer_name': customerName,
      'contact_number': contactNumber,
      'registration_number': registrationNumber,
      'brand': brand,
      'model': model,
      'vehicle_type': vehicleType.label,
      'fuel_type': fuelType.label,
      'created_at': createdAt,
    };
  }
}
