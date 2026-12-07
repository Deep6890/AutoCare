import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences storage for the currently active user session.
class SessionRepository {
  static const String _keyActiveUserId = 'active_user_id';
  static const String _keyActiveOrgId = 'active_organization_id';

  /// Returns the persisted active session IDs, or `null` if logged out.
  Future<({String userId, String organizationId})?> loadSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? userId = prefs.getString(_keyActiveUserId);
    final String? orgId = prefs.getString(_keyActiveOrgId);
    if (userId == null ||
        userId.isEmpty ||
        orgId == null ||
        orgId.isEmpty) {
      return null;
    }
    return (userId: userId, organizationId: orgId);
  }

  /// Persists the active user and organization session IDs.
  Future<void> saveSession({
    required String userId,
    required String organizationId,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await Future.wait<bool>(<Future<bool>>[
      prefs.setString(_keyActiveUserId, userId),
      prefs.setString(_keyActiveOrgId, organizationId),
    ]);
  }

  /// Clears only the active login session without deleting organization or user data.
  Future<void> clearSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await Future.wait<bool>(<Future<bool>>[
      prefs.remove(_keyActiveUserId),
      prefs.remove(_keyActiveOrgId),
    ]);
  }
}
