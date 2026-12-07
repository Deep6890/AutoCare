import 'package:flutter/foundation.dart';

import 'package:app/features/activity/services/activity_service.dart';
import '../data/auth_repository.dart';
import '../data/session_repository.dart';
import '../models/app_user.dart';
import '../models/organization.dart';
import '../models/user_permissions.dart';
import '../models/user_role.dart';
import 'password_hasher.dart';

/// Authentication, organization registration, employee management, and session
/// lifecycle controller.
class AuthService extends ChangeNotifier {
  AuthService({
    AuthRepository? authRepository,
    SessionRepository? sessionRepository,
    ActivityService? activityService,
  })  : _authRepository = authRepository ?? AuthRepository(),
        _sessionRepository = sessionRepository ?? SessionRepository(),
        _activityService = activityService ?? ActivityService();

  final AuthRepository _authRepository;
  final SessionRepository _sessionRepository;
  final ActivityService _activityService;

  static final RegExp _tenDigitsPattern = RegExp(r'^\d{10}$');
  static int _idSequence = 0;

  Organization? _organization;
  AppUser? _currentUser;
  bool _initialized = false;

  /// Registered organization, or `null` before initial setup.
  Organization? get organization => _organization;

  /// Currently logged-in user, or `null` when logged out.
  AppUser? get currentUser => _currentUser;

  /// Whether an organization already exists on this installation.
  bool get hasOrganization => _organization != null;

  /// Whether an active authenticated session exists.
  bool get isAuthenticated => _organization != null && _currentUser != null;

  /// Whether initial session restoration has completed.
  bool get isInitialized => _initialized;

  /// Normalizes login usernames for case-insensitive uniqueness.
  static String normalizeUsername(String value) => value.trim().toLowerCase();

  /// Restores the organization and active session (if not logged out).
  Future<void> initialize() async {
    _organization = await _authRepository.getPrimaryOrganization();
    _currentUser = null;

    if (_organization != null) {
      final ({String userId, String organizationId})? session =
          await _sessionRepository.loadSession();
      if (session != null && session.organizationId == _organization!.id) {
        final AppUser? user = await _authRepository.findById(
          session.userId,
          session.organizationId,
        );
        if (user != null && user.isActive) {
          _currentUser = user;
        } else {
          await _sessionRepository.clearSession();
        }
      } else if (session != null) {
        await _sessionRepository.clearSession();
      }
    } else {
      await _sessionRepository.clearSession();
    }

    _initialized = true;
    notifyListeners();
  }

  /// Registers the service centre organization once and logs in its Founder.
  Future<AppUser> registerOrganization({
    required String serviceCentreName,
    required String ownerName,
    required String contactNumber,
    required String username,
    required String password,
  }) async {
    final Organization? existingOrg =
        await _authRepository.getPrimaryOrganization();
    if (existingOrg != null) {
      _organization = existingOrg;
      notifyListeners();
      throw StateError(
        'Organization "${existingOrg.name}" is already registered. Please log in.',
      );
    }

    final String trimmedCentre = serviceCentreName.trim();
    final String trimmedOwner = ownerName.trim();
    final String trimmedContact = contactNumber.trim();
    final String normalizedUsername = normalizeUsername(username);

    if (trimmedCentre.isEmpty) {
      throw ArgumentError('Service centre name is required.');
    }
    if (trimmedOwner.isEmpty) {
      throw ArgumentError('Owner/founder name is required.');
    }
    if (!_tenDigitsPattern.hasMatch(trimmedContact)) {
      throw ArgumentError('Contact number must contain exactly 10 digits.');
    }
    if (normalizedUsername.length < 3) {
      throw ArgumentError('Username must be at least 3 characters.');
    }
    if (password.length < 4) {
      throw ArgumentError('Password must be at least 4 characters.');
    }
    if (await _authRepository.existsByUsername(normalizedUsername)) {
      throw ArgumentError('Username "$normalizedUsername" is already in use.');
    }

    final DateTime now = DateTime.now();
    final String timestamp = now.toIso8601String();
    final String orgId = _nextId('org', now);
    final String founderId = _nextId('usr', now);

    final Organization org = Organization(
      id: orgId,
      name: trimmedCentre,
      ownerName: trimmedOwner,
      contactNumber: trimmedContact,
      founderUserId: founderId,
      createdAt: timestamp,
    );

    final AppUser founder = AppUser(
      id: founderId,
      organizationId: orgId,
      name: trimmedOwner,
      contactNumber: trimmedContact,
      username: normalizedUsername,
      passwordHash: PasswordHasher.hash(password),
      role: UserRole.founder,
      permissions: UserPermissions.founderAll,
      isActive: true,
      createdAt: timestamp,
    );

    await _authRepository.createOrganizationWithFounder(
      organization: org,
      founder: founder,
    );
    await _sessionRepository.saveSession(
      userId: founder.id,
      organizationId: org.id,
    );

    _organization = org;
    _currentUser = founder;

    await _activityService.record(
      user: founder,
      actionType: 'Organization Registered',
      newValue: '${org.name} (Founder: ${founder.name})',
    );

    notifyListeners();
    return founder;
  }

  /// Registers an employee inside the Founder's existing organization.
  Future<AppUser> registerEmployee({
    required String name,
    required String contactNumber,
    required String username,
    required String password,
    required UserRole role,
    UserPermissions? customPermissions,
  }) async {
    final AppUser actor = _requireFounder();
    final Organization org = _organization!;

    if (role == UserRole.founder) {
      throw ArgumentError(
        'Cannot assign Founder role to an employee account.',
      );
    }

    final String trimmedName = name.trim();
    final String trimmedContact = contactNumber.trim();
    final String normalizedUsername = normalizeUsername(username);

    if (trimmedName.isEmpty) {
      throw ArgumentError('Employee name is required.');
    }
    if (!_tenDigitsPattern.hasMatch(trimmedContact)) {
      throw ArgumentError('Contact number must contain exactly 10 digits.');
    }
    if (normalizedUsername.length < 3) {
      throw ArgumentError('Username must be at least 3 characters.');
    }
    if (password.length < 4) {
      throw ArgumentError('Password must be at least 4 characters.');
    }
    if (await _authRepository.existsByUsername(normalizedUsername)) {
      throw ArgumentError(
        'An account with username "$normalizedUsername" already exists.',
      );
    }

    final DateTime now = DateTime.now();
    final AppUser employee = AppUser(
      id: _nextId('usr', now),
      organizationId: org.id,
      name: trimmedName,
      contactNumber: trimmedContact,
      username: normalizedUsername,
      passwordHash: PasswordHasher.hash(password),
      role: role,
      permissions: customPermissions ?? UserPermissions.forRole(role),
      isActive: true,
      createdAt: now.toIso8601String(),
    );

    await _authRepository.insertUser(employee);
    await _activityService.record(
      user: actor,
      actionType: 'Employee Registered',
      newValue: '${employee.name} (${employee.role.label})',
    );
    notifyListeners();
    return employee;
  }

  /// Updates an employee's role, permissions, or active flag (Founder only).
  Future<void> updateEmployeeAccess({
    required AppUser employee,
    required UserRole role,
    required UserPermissions permissions,
    required bool isActive,
  }) async {
    final AppUser actor = _requireFounder();
    if (employee.isFounder) {
      throw StateError('Founder permissions cannot be restricted.');
    }
    if (role == UserRole.founder) {
      throw ArgumentError('Cannot promote an employee to Founder.');
    }

    await _authRepository.updateEmployeeAccess(
      userId: employee.id,
      organizationId: actor.organizationId,
      role: role,
      permissions: permissions,
      isActive: isActive,
    );

    await _activityService.record(
      user: actor,
      actionType: 'Employee Permissions Updated',
      previousValue: '${employee.name} (${employee.role.label})',
      newValue: '${employee.name} (${role.label}, active: $isActive)',
    );
    notifyListeners();
  }

  /// Lists all employee accounts belonging to the active organization.
  Future<List<AppUser>> getOrganizationEmployees() {
    final AppUser actor = _requireFounder();
    return _authRepository.getEmployees(actor.organizationId);
  }

  /// Updates the organization's display name (Founder only).
  Future<void> updateOrganizationName(String name) async {
    final AppUser actor = _requireFounder();
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Organization name cannot be empty.');
    }
    await _authRepository.updateOrganizationName(actor.organizationId, trimmed);
    final Organization current = _organization!;
    _organization = Organization(
      id: current.id,
      name: trimmed,
      ownerName: current.ownerName,
      contactNumber: current.contactNumber,
      founderUserId: current.founderUserId,
      createdAt: current.createdAt,
    );
    notifyListeners();
  }

  /// Authenticates a Founder or employee using individual credentials.
  Future<AppUser> login({
    required String username,
    required String password,
  }) async {
    final Organization? org =
        _organization ?? await _authRepository.getPrimaryOrganization();
    if (org == null) {
      throw StateError('No organization is registered yet.');
    }

    final String normalizedUsername = normalizeUsername(username);
    if (normalizedUsername.isEmpty || password.isEmpty) {
      throw ArgumentError('Username and password are required.');
    }

    final AppUser? user = await _authRepository.findByUsername(normalizedUsername);
    if (user == null ||
        user.organizationId != org.id ||
        !PasswordHasher.verify(password, user.passwordHash)) {
      throw ArgumentError('Invalid username or password.');
    }

    if (!user.isActive) {
      throw StateError(
        'This employee account has been disabled by the Founder.',
      );
    }

    await _sessionRepository.saveSession(
      userId: user.id,
      organizationId: org.id,
    );

    _organization = org;
    _currentUser = user;
    notifyListeners();
    return user;
  }

  /// Clears only the active login session while keeping all organization data.
  Future<void> logout() async {
    await _sessionRepository.clearSession();
    _currentUser = null;
    notifyListeners();
  }

  AppUser _requireFounder() {
    final AppUser? user = _currentUser;
    if (user == null || _organization == null) {
      throw StateError('No active authenticated session.');
    }
    if (!user.isFounder) {
      throw StateError('Only the organization Founder can perform this action.');
    }
    return user;
  }

  String _nextId(String prefix, DateTime now) {
    _idSequence++;
    return '${prefix}_${now.microsecondsSinceEpoch}_$_idSequence';
  }
}
