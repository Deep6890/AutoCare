import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/vehicles/data/vehicle_repository.dart';
import 'package:app/features/vehicles/models/vehicle.dart';

import '../data/service_booking_repository.dart';
import '../models/billing_breakdown.dart';
import '../models/payment_status.dart';
import '../models/service_booking.dart';
import '../models/service_booking_item.dart';
import '../models/service_item_option.dart';
import '../models/service_status.dart';
import 'billing_calculator.dart';

/// Business logic service for validating, creating, and logging service bookings.
class ServiceBookingService {
  ServiceBookingService({
    ServiceBookingRepository? bookingRepository,
    VehicleRepository? vehicleRepository,
    ActivityService? activityService,
  })  : _bookingRepository = bookingRepository ?? ServiceBookingRepository(),
        _vehicleRepository = vehicleRepository ?? VehicleRepository(),
        _activityService = activityService ?? ActivityService();

  final ServiceBookingRepository _bookingRepository;
  final VehicleRepository _vehicleRepository;
  final ActivityService _activityService;

  /// Returns all vehicle IDs in [organizationId] with an active booking.
  Future<Set<int>> getActiveVehicleIds({required String organizationId}) =>
      _bookingRepository.getActiveVehicleIds(organizationId: organizationId);

  /// Returns previous service bookings for [vehicleId] in [organizationId].
  Future<List<ServiceBooking>> getVehicleHistory(
    int vehicleId, {
    required String organizationId,
  }) {
    return _bookingRepository.getBookings(
      organizationId: organizationId,
      vehicleId: vehicleId,
    );
  }

  /// Validates permissions and business rules, calculates billing, and creates
  /// a new booking in `Booked` + `Unpaid` state for [actor]'s organization.
  Future<ServiceBooking> createBooking({
    required AppUser actor,
    required int vehicleId,
    required DateTime bookingDate,
    required DateTime expectedDeliveryDate,
    required List<ServiceItemOption> selectedServices,
    required double sparePartsCharges,
  }) async {
    if (!actor.isFounder && !actor.permissions.canCreateBookings) {
      throw StateError('You do not have permission to create bookings.');
    }

    final Vehicle? vehicle = await _vehicleRepository.getById(
      vehicleId,
      organizationId: actor.organizationId,
    );
    if (vehicle == null) {
      throw ArgumentError('Selected vehicle is not registered in your organization.');
    }

    if (selectedServices.isEmpty) {
      throw ArgumentError('Select at least one service.');
    }

    if (sparePartsCharges < 0) {
      throw ArgumentError('Additional spare parts charges cannot be negative.');
    }

    final DateTime bookingDay = DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
    );
    final DateTime deliveryDay = DateTime(
      expectedDeliveryDate.year,
      expectedDeliveryDate.month,
      expectedDeliveryDate.day,
    );
    if (deliveryDay.isBefore(bookingDay)) {
      throw ArgumentError(
        'Expected delivery date cannot be earlier than the booking date.',
      );
    }

    final bool hasActiveBooking =
        await _bookingRepository.hasActiveBookingForVehicle(
      vehicleId,
      organizationId: actor.organizationId,
    );
    if (hasActiveBooking) {
      throw StateError(
        'Vehicle ${vehicle.registrationNumber} already has an active service booking. Complete the active service before creating a new booking.',
      );
    }

    final BillingBreakdown billing = BillingCalculator.calculate(
      vehicleType: vehicle.vehicleType,
      selectedServices: selectedServices,
      sparePartsCharges: sparePartsCharges,
    );

    final List<ServiceBookingItem> items = selectedServices
        .map(
          (ServiceItemOption option) => ServiceBookingItem(
            serviceCode: option.code,
            serviceName: option.name,
            unitPrice: option.priceFor(vehicle.vehicleType),
          ),
        )
        .toList();

    final ServiceBooking booking = ServiceBooking(
      organizationId: actor.organizationId,
      createdByUserId: actor.id,
      createdByUserName: actor.name,
      vehicleId: vehicle.id!,
      vehicleNumber: vehicle.registrationNumber,
      customerName: vehicle.customerName,
      vehicleType: vehicle.vehicleType,
      bookingDate: _formatDate(bookingDay),
      expectedDeliveryDate: _formatDate(deliveryDay),
      serviceCharges: billing.serviceCharges,
      sparePartsCharges: billing.sparePartsCharges,
      subtotal: billing.subtotal,
      discountAmount: billing.discountAmount,
      amountAfterDiscount: billing.amountAfterDiscount,
      gstAmount: billing.gstAmount,
      totalAmount: billing.totalAmount,
      paymentStatus: PaymentStatus.unpaid,
      serviceStatus: ServiceStatus.booked,
      createdAt: DateTime.now().toIso8601String(),
      items: items,
    );

    final ServiceBooking saved = await _bookingRepository.insertBooking(booking);
    final String serviceList =
        items.map((ServiceBookingItem item) => item.serviceName).join(', ');
    await _activityService.record(
      user: actor,
      vehicleId: saved.vehicleId,
      bookingId: saved.id,
      actionType: 'Service Booking Created',
      newValue:
          '${saved.vehicleNumber} • $serviceList (${CurrencyFormatter.formatInr(saved.totalAmount)})',
    );
    return saved;
  }

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }
}
