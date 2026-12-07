import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/auth/models/app_user.dart';

import '../data/vehicle_repository.dart';
import '../models/fuel_type.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';

/// Business logic, permission checks, and activity logging for vehicle management.
class VehicleService {
  VehicleService({
    VehicleRepository? repository,
    ActivityService? activityService,
  })  : _repository = repository ?? VehicleRepository(),
        _activityService = activityService ?? ActivityService();

  final VehicleRepository _repository;
  final ActivityService _activityService;

  static final RegExp _tenDigitsPattern = RegExp(r'^\d{10}$');

  /// Normalizes a vehicle registration number (trimmed uppercase, spaces stripped).
  static String normalizeRegistration(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), '').toUpperCase();
  }

  /// Validates permissions and fields, then registers a new vehicle in [actor]'s org.
  Future<Vehicle> registerVehicle({
    required AppUser actor,
    required String customerName,
    required String contactNumber,
    required String registrationNumber,
    required String brand,
    required String model,
    required VehicleType vehicleType,
    required FuelType fuelType,
  }) async {
    if (!actor.isFounder && !actor.permissions.canManageVehicles) {
      throw StateError('You do not have permission to register vehicles.');
    }

    final String normalizedReg = normalizeRegistration(registrationNumber);
    _validateFields(
      customerName: customerName,
      contactNumber: contactNumber,
      registrationNumber: normalizedReg,
      brand: brand,
      model: model,
    );

    final bool duplicate = await _repository.existsByRegistration(
      normalizedReg,
      organizationId: actor.organizationId,
    );
    if (duplicate) {
      throw ArgumentError(
        'Vehicle registration number "$normalizedReg" is already registered.',
      );
    }

    final Vehicle vehicle = Vehicle(
      organizationId: actor.organizationId,
      createdByUserId: actor.id,
      createdByUserName: actor.name,
      customerName: customerName.trim(),
      contactNumber: contactNumber.trim(),
      registrationNumber: normalizedReg,
      brand: brand.trim(),
      model: model.trim(),
      vehicleType: vehicleType,
      fuelType: fuelType,
      createdAt: DateTime.now().toIso8601String(),
    );

    final Vehicle saved = await _repository.insert(vehicle);
    await _activityService.record(
      user: actor,
      vehicleId: saved.id,
      actionType: 'Vehicle Registered',
      newValue:
          '${saved.registrationNumber} (${saved.brand} ${saved.model}, ${saved.customerName})',
    );
    return saved;
  }

  /// Validates permissions and fields, then updates an existing registered vehicle.
  Future<Vehicle> updateVehicle({
    required AppUser actor,
    required Vehicle vehicle,
  }) async {
    if (!actor.isFounder && !actor.permissions.canManageVehicles) {
      throw StateError('You do not have permission to update vehicles.');
    }
    if (vehicle.id == null) {
      throw ArgumentError('Cannot update a vehicle without an id.');
    }

    final Vehicle? previous = await _repository.getById(
      vehicle.id!,
      organizationId: actor.organizationId,
    );
    if (previous == null) {
      throw StateError('Vehicle not found in your organization.');
    }

    final String normalizedReg =
        normalizeRegistration(vehicle.registrationNumber);
    _validateFields(
      customerName: vehicle.customerName,
      contactNumber: vehicle.contactNumber,
      registrationNumber: normalizedReg,
      brand: vehicle.brand,
      model: vehicle.model,
    );

    final bool duplicate = await _repository.existsByRegistration(
      normalizedReg,
      organizationId: actor.organizationId,
      excludeId: vehicle.id,
    );
    if (duplicate) {
      throw ArgumentError(
        'Vehicle registration number "$normalizedReg" belongs to another vehicle.',
      );
    }

    final Vehicle updated = previous.copyWith(
      customerName: vehicle.customerName.trim(),
      contactNumber: vehicle.contactNumber.trim(),
      registrationNumber: normalizedReg,
      brand: vehicle.brand.trim(),
      model: vehicle.model.trim(),
      vehicleType: vehicle.vehicleType,
      fuelType: vehicle.fuelType,
    );

    await _repository.update(updated);
    await _activityService.record(
      user: actor,
      vehicleId: updated.id,
      actionType: 'Vehicle Updated',
      previousValue:
          '${previous.registrationNumber} (${previous.brand} ${previous.model}, ${previous.customerName})',
      newValue:
          '${updated.registrationNumber} (${updated.brand} ${updated.model}, ${updated.customerName})',
    );
    return updated;
  }

  /// Deletes a vehicle only if authorized and if no service history exists.
  Future<void> deleteVehicle({
    required AppUser actor,
    required int vehicleId,
  }) async {
    if (!actor.isFounder && !actor.permissions.canDeleteRecords) {
      throw StateError('You do not have permission to delete vehicles.');
    }

    final Vehicle? existing = await _repository.getById(
      vehicleId,
      organizationId: actor.organizationId,
    );
    if (existing == null) {
      throw StateError('Vehicle not found in your organization.');
    }

    final int bookingCount = await _repository.countAssociatedBookings(
      vehicleId,
      organizationId: actor.organizationId,
    );
    if (bookingCount > 0) {
      throw StateError(
        'Cannot delete this vehicle because it has $bookingCount associated service record(s). Service history must be preserved.',
      );
    }

    await _repository.delete(
      vehicleId,
      organizationId: actor.organizationId,
    );
    await _activityService.record(
      user: actor,
      vehicleId: vehicleId,
      actionType: 'Vehicle Deleted',
      previousValue:
          '${existing.registrationNumber} (${existing.brand} ${existing.model})',
    );
  }

  /// Fetches vehicles in [organizationId] filtered by optional query and type.
  Future<List<Vehicle>> getVehicles({
    required String organizationId,
    String searchQuery = '',
    VehicleType? vehicleType,
  }) {
    return _repository.getAll(
      organizationId: organizationId,
      searchQuery: searchQuery,
      vehicleType: vehicleType,
    );
  }

  /// Fetches a single vehicle by [id] in [organizationId].
  Future<Vehicle?> getVehicleById(
    int id, {
    required String organizationId,
  }) =>
      _repository.getById(id, organizationId: organizationId);

  void _validateFields({
    required String customerName,
    required String contactNumber,
    required String registrationNumber,
    required String brand,
    required String model,
  }) {
    if (customerName.trim().isEmpty) {
      throw ArgumentError('Customer name is required.');
    }
    if (!_tenDigitsPattern.hasMatch(contactNumber.trim())) {
      throw ArgumentError('Contact number must contain exactly 10 digits.');
    }
    if (registrationNumber.trim().isEmpty) {
      throw ArgumentError('Vehicle registration number is required.');
    }
    if (brand.trim().isEmpty) {
      throw ArgumentError('Vehicle brand is required.');
    }
    if (model.trim().isEmpty) {
      throw ArgumentError('Vehicle model is required.');
    }
  }
}
