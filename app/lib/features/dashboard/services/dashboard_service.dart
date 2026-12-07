import 'package:app/features/service_booking/data/service_booking_repository.dart';
import 'package:app/features/vehicles/data/vehicle_repository.dart';

import '../models/dashboard_metrics.dart';

/// Aggregates live organization-level dashboard metrics directly from SQLite.
class DashboardService {
  DashboardService({
    VehicleRepository? vehicleRepository,
    ServiceBookingRepository? bookingRepository,
  })  : _vehicleRepository = vehicleRepository ?? VehicleRepository(),
        _bookingRepository = bookingRepository ?? ServiceBookingRepository();

  final VehicleRepository _vehicleRepository;
  final ServiceBookingRepository _bookingRepository;

  /// Loads all five dashboard metrics scoped to [organizationId].
  Future<DashboardMetrics> loadMetrics({required String organizationId}) async {
    final int totalVehicles =
        await _vehicleRepository.countAll(organizationId: organizationId);
    final ({int total, int pending, int completed, double revenue}) aggregates =
        await _bookingRepository.getDashboardAggregates(
      organizationId: organizationId,
    );

    return DashboardMetrics(
      totalVehicles: totalVehicles,
      totalServiceRequests: aggregates.total,
      pendingServiceRequests: aggregates.pending,
      completedServiceRequests: aggregates.completed,
      totalRevenueCollected: aggregates.revenue,
    );
  }
}
