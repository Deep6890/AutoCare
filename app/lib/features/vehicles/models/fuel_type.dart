/// Supported fuel types in AutoCare.
enum FuelType {
  petrol('Petrol'),
  diesel('Diesel'),
  electric('Electric'),
  cng('CNG');

  const FuelType(this.label);

  /// Human-readable persisted label.
  final String label;

  /// Parses a stored label into [FuelType].
  static FuelType fromLabel(String value) {
    for (final FuelType type in FuelType.values) {
      if (type.label == value) {
        return type;
      }
    }
    throw ArgumentError.value(value, 'value', 'Unknown FuelType');
  }
}
