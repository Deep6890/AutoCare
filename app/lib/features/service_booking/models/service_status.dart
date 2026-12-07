/// Exact service tracking statuses required by the specification.
enum ServiceStatus {
  booked('Booked'),
  inProgress('In Progress'),
  readyForDelivery('Ready for Delivery'),
  delivered('Delivered');

  const ServiceStatus(this.label);

  /// Human-readable and persisted status value.
  final String label;

  /// Whether a booking in this status counts as active.
  bool get isActive => this != ServiceStatus.delivered;

  /// Parses a persisted string into [ServiceStatus].
  static ServiceStatus fromLabel(String value) {
    for (final ServiceStatus status in ServiceStatus.values) {
      if (status.label == value) {
        return status;
      }
    }
    throw ArgumentError.value(value, 'value', 'Unknown ServiceStatus');
  }
}
