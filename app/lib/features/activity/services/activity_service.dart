import 'package:app/features/auth/models/app_user.dart';

import '../data/activity_repository.dart';
import '../models/activity_log.dart';

/// Append-only audit service recording who performed every key operation.
class ActivityService {
  ActivityService({ActivityRepository? repository})
      : _repository = repository ?? ActivityRepository();

  final ActivityRepository _repository;
  static int _sequence = 0;

  /// Records a tracked action performed by [user].
  Future<void> record({
    required AppUser user,
    required String actionType,
    int? vehicleId,
    int? bookingId,
    String? previousValue,
    String? newValue,
  }) async {
    final DateTime now = DateTime.now();
    _sequence++;
    final ActivityLog entry = ActivityLog(
      id: 'act_${now.microsecondsSinceEpoch}_$_sequence',
      organizationId: user.organizationId,
      userId: user.id,
      userName: user.name,
      userRole: user.role.label,
      vehicleId: vehicleId,
      bookingId: bookingId,
      actionType: actionType,
      previousValue: previousValue,
      newValue: newValue,
      createdAt: now.toIso8601String(),
    );
    await _repository.insert(entry);
  }

  /// Lists recent organization activity logs (requires Founder or log permission).
  Future<List<ActivityLog>> getOrganizationLogs(AppUser user) {
    if (!user.isFounder && !user.permissions.canViewActivityLogs) {
      throw StateError(
        'You do not have permission to view organization activity logs.',
      );
    }
    return _repository.getByOrganization(user.organizationId);
  }

  /// Lists traceable service-level activity history for a booking.
  Future<List<ActivityLog>> getBookingLogs({
    required String organizationId,
    required int bookingId,
  }) {
    return _repository.getByBooking(
      organizationId: organizationId,
      bookingId: bookingId,
    );
  }
}
