import 'package:app/core/database/database.dart';
import 'package:app/features/vehicles/models/vehicle_type.dart';

import 'billing_breakdown.dart';
import 'payment_status.dart';
import 'service_booking_item.dart';
import 'service_status.dart';

/// Persisted service booking and billing record scoped to an organization.
class ServiceBooking implements DataModel {
  const ServiceBooking({
    this.id,
    this.organizationId = '',
    this.createdByUserId = '',
    this.createdByUserName = '',
    required this.vehicleId,
    required this.vehicleNumber,
    required this.customerName,
    required this.vehicleType,
    required this.bookingDate,
    required this.expectedDeliveryDate,
    this.completedAt,
    required this.serviceCharges,
    required this.sparePartsCharges,
    required this.subtotal,
    required this.discountAmount,
    required this.amountAfterDiscount,
    required this.gstAmount,
    required this.totalAmount,
    this.isAmountAdjusted = false,
    required this.paymentStatus,
    required this.serviceStatus,
    required this.createdAt,
    this.items = const <ServiceBookingItem>[],
  });

  final int? id;
  final String organizationId;
  final String createdByUserId;
  final String createdByUserName;
  final int vehicleId;
  final String vehicleNumber;
  final String customerName;
  final VehicleType vehicleType;
  final String bookingDate;
  final String expectedDeliveryDate;
  final String? completedAt;
  final double serviceCharges;
  final double sparePartsCharges;
  final double subtotal;
  final double discountAmount;
  final double amountAfterDiscount;
  final double gstAmount;
  final double totalAmount;
  final bool isAmountAdjusted;
  final PaymentStatus paymentStatus;
  final ServiceStatus serviceStatus;
  final String createdAt;
  final List<ServiceBookingItem> items;

  /// Returns a [BillingBreakdown] snapshot for this booking.
  BillingBreakdown get billingBreakdown => BillingBreakdown(
        serviceCharges: serviceCharges,
        sparePartsCharges: sparePartsCharges,
        subtotal: subtotal,
        discountAmount: discountAmount,
        amountAfterDiscount: amountAfterDiscount,
        gstAmount: gstAmount,
        totalAmount: totalAmount,
      );

  /// Constructs a [ServiceBooking] from a SQLite row map and optional [items].
  factory ServiceBooking.fromMap(
    Map<String, Object?> map, {
    List<ServiceBookingItem> items = const <ServiceBookingItem>[],
  }) {
    return ServiceBooking(
      id: map['id'] as int?,
      organizationId: (map['organization_id'] as String?) ?? '',
      createdByUserId: (map['created_by_user_id'] as String?) ?? '',
      createdByUserName: (map['created_by_user_name'] as String?) ?? '',
      vehicleId: map['vehicle_id'] as int,
      vehicleNumber: map['vehicle_number'] as String,
      customerName: (map['customer_name'] as String?) ?? '',
      vehicleType: VehicleType.fromLabel(map['vehicle_type'] as String),
      bookingDate: map['booking_date'] as String,
      expectedDeliveryDate: map['expected_delivery_date'] as String,
      completedAt: map['completed_at'] as String?,
      serviceCharges: (map['service_charges'] as num).toDouble(),
      sparePartsCharges: (map['spare_parts_charges'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
      discountAmount: (map['discount_amount'] as num).toDouble(),
      amountAfterDiscount: (map['amount_after_discount'] as num).toDouble(),
      gstAmount: (map['gst_amount'] as num).toDouble(),
      totalAmount: (map['total_amount'] as num).toDouble(),
      isAmountAdjusted: ((map['is_amount_adjusted'] as int?) ?? 0) == 1,
      paymentStatus: PaymentStatus.fromLabel(map['payment_status'] as String),
      serviceStatus: ServiceStatus.fromLabel(map['service_status'] as String),
      createdAt: map['created_at'] as String,
      items: items,
    );
  }

  /// Returns a copy with updated fields.
  ServiceBooking copyWith({
    int? id,
    String? organizationId,
    String? createdByUserId,
    String? createdByUserName,
    int? vehicleId,
    String? vehicleNumber,
    String? customerName,
    VehicleType? vehicleType,
    String? bookingDate,
    String? expectedDeliveryDate,
    String? completedAt,
    bool clearCompletedAt = false,
    double? serviceCharges,
    double? sparePartsCharges,
    double? subtotal,
    double? discountAmount,
    double? amountAfterDiscount,
    double? gstAmount,
    double? totalAmount,
    bool? isAmountAdjusted,
    PaymentStatus? paymentStatus,
    ServiceStatus? serviceStatus,
    String? createdAt,
    List<ServiceBookingItem>? items,
  }) {
    return ServiceBooking(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      createdByUserName: createdByUserName ?? this.createdByUserName,
      vehicleId: vehicleId ?? this.vehicleId,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      customerName: customerName ?? this.customerName,
      vehicleType: vehicleType ?? this.vehicleType,
      bookingDate: bookingDate ?? this.bookingDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      serviceCharges: serviceCharges ?? this.serviceCharges,
      sparePartsCharges: sparePartsCharges ?? this.sparePartsCharges,
      subtotal: subtotal ?? this.subtotal,
      discountAmount: discountAmount ?? this.discountAmount,
      amountAfterDiscount: amountAfterDiscount ?? this.amountAfterDiscount,
      gstAmount: gstAmount ?? this.gstAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      isAmountAdjusted: isAmountAdjusted ?? this.isAmountAdjusted,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      serviceStatus: serviceStatus ?? this.serviceStatus,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,
    );
  }

  @override
  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'organization_id': organizationId,
      'created_by_user_id': createdByUserId,
      'created_by_user_name': createdByUserName,
      'vehicle_id': vehicleId,
      'vehicle_number': vehicleNumber,
      'customer_name': customerName,
      'vehicle_type': vehicleType.label,
      'booking_date': bookingDate,
      'expected_delivery_date': expectedDeliveryDate,
      'completed_at': completedAt,
      'service_charges': serviceCharges,
      'spare_parts_charges': sparePartsCharges,
      'subtotal': subtotal,
      'discount_amount': discountAmount,
      'amount_after_discount': amountAfterDiscount,
      'gst_amount': gstAmount,
      'total_amount': totalAmount,
      'is_amount_adjusted': isAmountAdjusted ? 1 : 0,
      'payment_status': paymentStatus.label,
      'service_status': serviceStatus.label,
      'created_at': createdAt,
    };
  }
}
