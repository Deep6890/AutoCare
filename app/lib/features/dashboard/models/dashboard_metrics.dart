/// Dynamically calculated dashboard metrics from local SQLite records.
class DashboardMetrics {
  const DashboardMetrics({
    required this.totalVehicles,
    required this.totalServiceRequests,
    required this.pendingServiceRequests,
    required this.completedServiceRequests,
    required this.totalRevenueCollected,
  });

  static const DashboardMetrics empty = DashboardMetrics(
    totalVehicles: 0,
    totalServiceRequests: 0,
    pendingServiceRequests: 0,
    completedServiceRequests: 0,
    totalRevenueCollected: 0.0,
  );

  final int totalVehicles;
  final int totalServiceRequests;
  final int pendingServiceRequests;
  final int completedServiceRequests;
  final double totalRevenueCollected;
}
