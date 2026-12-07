import 'package:app/features/vehicles/models/vehicle_type.dart';

/// Predefined service catalog option with vehicle-type-specific pricing.
class ServiceItemOption {
  const ServiceItemOption({
    required this.code,
    required this.name,
    required this.twoWheelerPrice,
    required this.fourWheelerPrice,
  });

  final String code;
  final String name;
  final double twoWheelerPrice;
  final double fourWheelerPrice;

  /// Returns the INR price for the given [vehicleType].
  double priceFor(VehicleType vehicleType) {
    return switch (vehicleType) {
      VehicleType.twoWheeler => twoWheelerPrice,
      VehicleType.fourWheeler => fourWheelerPrice,
    };
  }
}
