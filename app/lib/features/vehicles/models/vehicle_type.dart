/// Supported vehicle types in AutoCare.
enum VehicleType {
  twoWheeler('Two-wheeler'),
  fourWheeler('Four-wheeler');

  const VehicleType(this.label);

  /// Human-readable persisted label.
  final String label;

  /// Parses a stored label into [VehicleType].
  static VehicleType fromLabel(String value) {
    for (final VehicleType type in VehicleType.values) {
      if (type.label == value) {
        return type;
      }
    }
    throw ArgumentError.value(value, 'value', 'Unknown VehicleType');
  }
}
