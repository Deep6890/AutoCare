/// Payment status stored independently from [ServiceStatus].
enum PaymentStatus {
  unpaid('Unpaid'),
  paid('Paid');

  const PaymentStatus(this.label);

  /// Human-readable and persisted payment status value.
  final String label;

  /// Parses a persisted string into [PaymentStatus].
  static PaymentStatus fromLabel(String value) {
    for (final PaymentStatus status in PaymentStatus.values) {
      if (status.label == value) {
        return status;
      }
    }
    throw ArgumentError.value(value, 'value', 'Unknown PaymentStatus');
  }
}
