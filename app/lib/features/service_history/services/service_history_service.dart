import 'package:app/core/utils/currency_formatter.dart';
import 'package:app/features/activity/models/activity_log.dart';
import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/service_booking/data/service_booking_repository.dart';
import 'package:app/features/service_booking/models/payment_status.dart';
import 'package:app/features/service_booking/models/service_booking.dart';
import 'package:app/features/service_booking/models/service_status.dart';

/// Organization-scoped service coordinating billing, payment, completion,
/// history, permissions, and traceable service-level activity logs.
class ServiceHistoryService {
  ServiceHistoryService({
    ServiceBookingRepository? repository,
    ActivityService? activityService,
  })  : _repository = repository ?? ServiceBookingRepository(),
        _activityService = activityService ?? ActivityService();

  final ServiceBookingRepository _repository;
  final ActivityService _activityService;

  /// Loads pending (not yet completed) service bookings in [organizationId].
  Future<List<ServiceBooking>> getPendingBookings({
    required String organizationId,
    String searchVehicleNumber = '',
    PaymentStatus? paymentStatus,
    int? vehicleId,
  }) {
    return _repository.getBookings(
      organizationId: organizationId,
      searchVehicleNumber: searchVehicleNumber,
      paymentStatus: paymentStatus,
      vehicleId: vehicleId,
      isCompleted: false,
    );
  }

  /// Loads billing records in [organizationId].
  Future<List<ServiceBooking>> getBillingBookings({
    required String organizationId,
    String searchVehicleNumber = '',
    PaymentStatus? paymentStatus,
    bool? isCompleted,
    int? vehicleId,
  }) {
    return _repository.getBookings(
      organizationId: organizationId,
      searchVehicleNumber: searchVehicleNumber,
      paymentStatus: paymentStatus,
      isCompleted: isCompleted,
      vehicleId: vehicleId,
    );
  }

  /// Loads completed service records (`Delivered`) in [organizationId].
  Future<List<ServiceBooking>> getCompletedHistory({
    required String organizationId,
    String searchVehicleNumber = '',
    PaymentStatus? paymentStatus,
    int? vehicleId,
  }) {
    return _repository.getBookings(
      organizationId: organizationId,
      searchVehicleNumber: searchVehicleNumber,
      paymentStatus: paymentStatus,
      vehicleId: vehicleId,
      isCompleted: true,
    );
  }

  /// Loads all bookings in [organizationId] with optional filters.
  Future<List<ServiceBooking>> getBookings({
    required String organizationId,
    String searchVehicleNumber = '',
    ServiceStatus? serviceStatus,
    PaymentStatus? paymentStatus,
    int? vehicleId,
  }) {
    return _repository.getBookings(
      organizationId: organizationId,
      searchVehicleNumber: searchVehicleNumber,
      serviceStatus: serviceStatus,
      paymentStatus: paymentStatus,
      vehicleId: vehicleId,
    );
  }

  /// Returns chronological activity records for [bookingId] in [organizationId].
  Future<List<ActivityLog>> getBookingActivity({
    required String organizationId,
    required int bookingId,
  }) {
    return _activityService.getBookingLogs(
      organizationId: organizationId,
      bookingId: bookingId,
    );
  }

  /// Marks an unpaid booking as Paid without modifying service completion status.
  Future<void> markAsPaid({
    required AppUser actor,
    required int bookingId,
  }) async {
    if (!actor.isFounder && !actor.permissions.canModifyBilling) {
      throw StateError(
        'You do not have permission to record or modify payments.',
      );
    }

    final ServiceBooking? current = await _repository.getById(
      bookingId,
      organizationId: actor.organizationId,
    );
    if (current == null) {
      throw StateError('Service booking not found in your organization.');
    }
    if (current.paymentStatus == PaymentStatus.paid) {
      return;
    }

    await _repository.updatePaymentStatus(
      bookingId,
      PaymentStatus.paid,
      organizationId: actor.organizationId,
    );

    await _activityService.record(
      user: actor,
      vehicleId: current.vehicleId,
      bookingId: bookingId,
      actionType: 'Payment Received',
      previousValue: current.paymentStatus.label,
      newValue:
          '${PaymentStatus.paid.label} (${CurrencyFormatter.formatInr(current.totalAmount)})',
    );
  }

  /// Marks a service as completed (`Delivered`) and logs the responsible user.
  Future<void> markAsCompleted({
    required AppUser actor,
    required int bookingId,
  }) {
    return updateServiceStatus(
      actor: actor,
      bookingId: bookingId,
      status: ServiceStatus.delivered,
    );
  }

  /// Updates only the service status without changing payment status.
  Future<void> updateServiceStatus({
    required AppUser actor,
    required int bookingId,
    required ServiceStatus status,
  }) async {
    if (!actor.isFounder && !actor.permissions.canUpdateServiceStatus) {
      throw StateError(
        'You do not have permission to update service status.',
      );
    }

    final ServiceBooking? current = await _repository.getById(
      bookingId,
      organizationId: actor.organizationId,
    );
    if (current == null) {
      throw StateError('Service booking not found in your organization.');
    }
    if (current.serviceStatus == status) {
      return;
    }

    await _repository.updateServiceStatus(
      bookingId,
      status,
      organizationId: actor.organizationId,
    );

    final String actionType = switch (status) {
      ServiceStatus.inProgress => 'Service Started',
      ServiceStatus.delivered => 'Service Completed',
      _ => 'Service Status Updated',
    };

    await _activityService.record(
      user: actor,
      vehicleId: current.vehicleId,
      bookingId: bookingId,
      actionType: actionType,
      previousValue: current.serviceStatus.label,
      newValue: status == ServiceStatus.delivered ? 'Completed' : status.label,
    );
  }

  /// Updates the confirmed final bill amount for a booking.
  Future<void> updateBillAmount({
    required AppUser actor,
    required int bookingId,
    required double amount,
  }) async {
    if (!actor.isFounder && !actor.permissions.canModifyBilling) {
      throw StateError(
        'You do not have permission to modify billing amounts.',
      );
    }
    if (amount < 0) {
      throw ArgumentError('Final bill amount cannot be negative.');
    }

    final ServiceBooking? current = await _repository.getById(
      bookingId,
      organizationId: actor.organizationId,
    );
    if (current == null) {
      throw StateError('Service booking not found in your organization.');
    }

    final double rounded = (amount * 100).roundToDouble() / 100.0;
    await _repository.updateTotalAmount(
      bookingId,
      rounded,
      organizationId: actor.organizationId,
    );

    await _activityService.record(
      user: actor,
      vehicleId: current.vehicleId,
      bookingId: bookingId,
      actionType: 'Bill Amount Modified',
      previousValue: CurrencyFormatter.formatInr(current.totalAmount),
      newValue: CurrencyFormatter.formatInr(rounded),
    );
  }

  /// Explicitly deletes a completed historical booking record.
  Future<void> deleteHistoryRecord({
    required AppUser actor,
    required int bookingId,
  }) async {
    if (!actor.isFounder && !actor.permissions.canDeleteRecords) {
      throw StateError(
        'You do not have permission to delete service history records.',
      );
    }

    final ServiceBooking? current = await _repository.getById(
      bookingId,
      organizationId: actor.organizationId,
    );
    if (current == null) {
      throw StateError('Service booking not found in your organization.');
    }

    await _repository.deleteBooking(
      bookingId,
      organizationId: actor.organizationId,
    );

    await _activityService.record(
      user: actor,
      vehicleId: current.vehicleId,
      bookingId: bookingId,
      actionType: 'History Record Deleted',
      previousValue:
          '${current.vehicleNumber} (${CurrencyFormatter.formatInr(current.totalAmount)})',
    );
  }
}
