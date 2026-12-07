import 'package:app/core/database/database.dart';

/// Persisted selected service line item preserving historical pricing.
class ServiceBookingItem implements DataModel {
  const ServiceBookingItem({
    this.id,
    this.bookingId,
    required this.serviceCode,
    required this.serviceName,
    required this.unitPrice,
  });

  final int? id;
  final int? bookingId;
  final String serviceCode;
  final String serviceName;
  final double unitPrice;

  /// Constructs a [ServiceBookingItem] from a SQLite row map.
  factory ServiceBookingItem.fromMap(Map<String, Object?> map) {
    return ServiceBookingItem(
      id: map['id'] as int?,
      bookingId: map['booking_id'] as int?,
      serviceCode: map['service_code'] as String,
      serviceName: map['service_name'] as String,
      unitPrice: (map['unit_price'] as num).toDouble(),
    );
  }

  /// Returns a copy with updated fields.
  ServiceBookingItem copyWith({
    int? id,
    int? bookingId,
    String? serviceCode,
    String? serviceName,
    double? unitPrice,
  }) {
    return ServiceBookingItem(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      serviceCode: serviceCode ?? this.serviceCode,
      serviceName: serviceName ?? this.serviceName,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }

  @override
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      if (bookingId != null) 'booking_id': bookingId,
      'service_code': serviceCode,
      'service_name': serviceName,
      'unit_price': unitPrice,
    };
  }
}
