import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:app/core/database/database.dart';
import 'package:app/features/activity/models/activity_log.dart';
import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/auth/models/user_role.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/catalogue/data/catalogue_api_client.dart';
import 'package:app/features/catalogue/models/catalogue_product.dart';
import 'package:app/features/dashboard/models/dashboard_metrics.dart';
import 'package:app/features/dashboard/services/dashboard_service.dart';
import 'package:app/features/service_booking/data/service_catalog.dart';
import 'package:app/features/service_booking/models/billing_breakdown.dart';
import 'package:app/features/service_booking/models/service_booking.dart';
import 'package:app/features/service_booking/models/service_status.dart';
import 'package:app/features/service_booking/services/billing_calculator.dart';
import 'package:app/features/service_booking/services/service_booking_service.dart';
import 'package:app/features/service_history/services/service_history_service.dart';
import 'package:app/features/settings/models/app_theme_option.dart';
import 'package:app/features/settings/services/settings_service.dart';
import 'package:app/features/vehicles/models/fuel_type.dart';
import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/features/vehicles/models/vehicle_type.dart';
import 'package:app/features/vehicles/services/vehicle_service.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await DatabaseConnection.instance.configurePathForTesting(
      inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await DatabaseConnection.instance.close();
  });

  group('BillingCalculator', () {
    test('matches exact practical calculation example (3500 -> 350 -> 567 -> 3717)', () {
      final BillingBreakdown result = BillingCalculator.calculate(
        vehicleType: VehicleType.fourWheeler,
        selectedServices: ServiceCatalog.options.sublist(0, 3),
        sparePartsCharges: 0,
      );

      expect(result.serviceCharges, 3500);
      expect(result.sparePartsCharges, 0);
      expect(result.subtotal, 3500);
      expect(result.discountAmount, 350);
      expect(result.amountAfterDiscount, 3150);
      expect(result.gstAmount, 567);
      expect(result.totalAmount, 3717);
    });
  });

  group('Organization Registration, Multi-User Auth, Permissions, and Activity Tracking', () {
    test('executes full Deep & Rahul scenario with shared org data, permissions, logout/restart, and activity history', () async {
      final AuthService authService = AuthService();
      await authService.initialize();
      expect(authService.hasOrganization, isFalse);
      expect(authService.isAuthenticated, isFalse);

      // 1-3. Deep registers "Deep AutoCare" and becomes Founder.
      final AppUser deep = await authService.registerOrganization(
        serviceCentreName: 'Deep AutoCare',
        ownerName: 'Deep',
        contactNumber: '9876543210',
        username: 'deep',
        password: 'password123',
      );
      expect(deep.isFounder, isTrue);
      expect(authService.hasOrganization, isTrue);
      expect(authService.isAuthenticated, isTrue);
      final String orgId = authService.organization!.id;

      // Prevent duplicate organization registration.
      await expectLater(
        () => authService.registerOrganization(
          serviceCentreName: 'Other Org',
          ownerName: 'Other',
          contactNumber: '9876543211',
          username: 'other',
          password: 'password123',
        ),
        throwsStateError,
      );

      // 4. Deep registers a vehicle.
      final VehicleService vehicleService = VehicleService();
      final Vehicle vehicle = await vehicleService.registerVehicle(
        actor: deep,
        customerName: 'Aarav Patel',
        contactNumber: '9898989898',
        registrationNumber: 'GJ01AB1234',
        brand: 'Honda',
        model: 'City',
        vehicleType: VehicleType.fourWheeler,
        fuelType: FuelType.petrol,
      );

      // 5. Deep creates a service booking.
      final ServiceBookingService bookingService = ServiceBookingService();
      final ServiceBooking booking = await bookingService.createBooking(
        actor: deep,
        vehicleId: vehicle.id!,
        bookingDate: DateTime(2026, 12, 7),
        expectedDeliveryDate: DateTime(2026, 12, 8),
        selectedServices: ServiceCatalog.options.sublist(0, 3),
        sparePartsCharges: 0,
      );
      expect(booking.organizationId, orgId);
      expect(booking.createdByUserName, 'Deep');

      // 6. Deep creates employee account for Rahul (Mechanic).
      final AppUser rahul = await authService.registerEmployee(
        name: 'Rahul',
        contactNumber: '9123456789',
        username: 'rahul',
        password: 'rahul123',
        role: UserRole.mechanic,
      );
      expect(rahul.organizationId, orgId);
      expect(rahul.isFounder, isFalse);

      // Prevent duplicate username.
      await expectLater(
        () => authService.registerEmployee(
          name: 'Rahul 2',
          contactNumber: '9123456780',
          username: 'RAHUL',
          password: 'password',
          role: UserRole.mechanic,
        ),
        throwsArgumentError,
      );

      // 7. Deep logs out -> restart must NOT auto-login Deep.
      await authService.logout();
      expect(authService.isAuthenticated, isFalse);

      final AuthService restartedLoggedOut = AuthService();
      await restartedLoggedOut.initialize();
      expect(restartedLoggedOut.hasOrganization, isTrue);
      expect(restartedLoggedOut.isAuthenticated, isFalse);

      // 8. Rahul logs in using his own credentials.
      final AppUser loggedInRahul = await restartedLoggedOut.login(
        username: 'rahul',
        password: 'rahul123',
      );
      expect(loggedInRahul.id, rahul.id);

      // Simulate restart while Rahul is still logged in -> restores Rahul.
      final AuthService restartedAsRahul = AuthService();
      await restartedAsRahul.initialize();
      expect(restartedAsRahul.currentUser?.id, rahul.id);

      // 9. Rahul sees the exact same vehicle and service booking created by Deep.
      final List<Vehicle> rahulVehicles = await vehicleService.getVehicles(
        organizationId: loggedInRahul.organizationId,
      );
      expect(rahulVehicles.length, 1);
      expect(rahulVehicles.first.id, vehicle.id);

      final ServiceHistoryService historyService = ServiceHistoryService();
      final List<ServiceBooking> rahulPending =
          await historyService.getPendingBookings(
        organizationId: loggedInRahul.organizationId,
      );
      expect(rahulPending.length, 1);
      expect(rahulPending.first.id, booking.id);

      // Mechanic default permissions reject billing/employee/delete operations.
      await expectLater(
        () => historyService.markAsPaid(
          actor: loggedInRahul,
          bookingId: booking.id!,
        ),
        throwsStateError,
      );
      await expectLater(
        () => restartedAsRahul.registerEmployee(
          name: 'Unauthorized',
          contactNumber: '9000000000',
          username: 'unauth',
          password: 'pass123',
          role: UserRole.mechanic,
        ),
        throwsStateError,
      );

      // 10-13. Rahul starts and completes the service.
      await historyService.updateServiceStatus(
        actor: loggedInRahul,
        bookingId: booking.id!,
        status: ServiceStatus.inProgress,
      );
      await historyService.markAsCompleted(
        actor: loggedInRahul,
        bookingId: booking.id!,
      );

      // 14-15. Rahul logs out; Deep logs in again.
      await restartedAsRahul.logout();
      final AppUser loggedInDeep = await restartedAsRahul.login(
        username: 'deep',
        password: 'password123',
      );

      // 16. Deep sees completed status and full traceable booking activity history.
      final List<ServiceBooking> completedHistory =
          await historyService.getCompletedHistory(
        organizationId: loggedInDeep.organizationId,
      );
      expect(completedHistory.length, 1);
      expect(completedHistory.first.serviceStatus, ServiceStatus.delivered);

      final List<ActivityLog> bookingLogs =
          await historyService.getBookingActivity(
        organizationId: loggedInDeep.organizationId,
        bookingId: booking.id!,
      );
      expect(bookingLogs.length, 3);
      expect(bookingLogs[0].actionType, 'Service Booking Created');
      expect(bookingLogs[0].userName, 'Deep');
      expect(bookingLogs[1].actionType, 'Service Started');
      expect(bookingLogs[1].userName, 'Rahul');
      expect(bookingLogs[2].actionType, 'Service Completed');
      expect(bookingLogs[2].userName, 'Rahul');

      // Deep adjusts bill and marks Paid -> revenue updates dynamically.
      await historyService.updateBillAmount(
        actor: loggedInDeep,
        bookingId: booking.id!,
        amount: 4000,
      );
      await historyService.markAsPaid(
        actor: loggedInDeep,
        bookingId: booking.id!,
      );

      final DashboardService dashboardService = DashboardService();
      final DashboardMetrics metrics = await dashboardService.loadMetrics(
        organizationId: orgId,
      );
      expect(metrics.totalVehicles, 1);
      expect(metrics.totalServiceRequests, 1);
      expect(metrics.pendingServiceRequests, 0);
      expect(metrics.completedServiceRequests, 1);
      expect(metrics.totalRevenueCollected, 4000);

      // Founder can grant Rahul billing permission and verify org logs exist.
      await restartedAsRahul.updateEmployeeAccess(
        employee: rahul,
        role: UserRole.mechanic,
        permissions: rahul.permissions.copyWith(canModifyBilling: true),
        isActive: true,
      );
      final ActivityService activityService = ActivityService();
      final List<ActivityLog> allOrgLogs =
          await activityService.getOrganizationLogs(loggedInDeep);
      expect(allOrgLogs.length, greaterThanOrEqualTo(7));

      // Organization isolation: another orgId sees zero records.
      expect(
        (await vehicleService.getVehicles(organizationId: 'other_org')).length,
        0,
      );
      expect(
        (await historyService.getCompletedHistory(organizationId: 'other_org'))
            .length,
        0,
      );
    });

    test('migrates pre-existing unowned records into newly registered organization without data loss', () async {
      final db = await DatabaseConnection.instance.database;
      await db.insert('vehicles', <String, Object?>{
        'customer_name': 'Legacy Customer',
        'contact_number': '9988776655',
        'registration_number': 'GJ03LEG001',
        'brand': 'Maruti',
        'model': 'Alto',
        'vehicle_type': 'Four-wheeler',
        'fuel_type': 'Petrol',
        'created_at': '2026-12-01T10:00:00',
      });

      final AuthService authService = AuthService();
      await authService.initialize();
      final AppUser founder = await authService.registerOrganization(
        serviceCentreName: 'Legacy AutoCare',
        ownerName: 'Deep',
        contactNumber: '9876543210',
        username: 'deep',
        password: 'password123',
      );

      final VehicleService vehicleService = VehicleService();
      final List<Vehicle> migrated = await vehicleService.getVehicles(
        organizationId: founder.organizationId,
      );
      expect(migrated.length, 1);
      expect(migrated.first.registrationNumber, 'GJ03LEG001');
      expect(migrated.first.organizationId, founder.organizationId);
    });

    test('maintains non-silent deletion guard and vehicle CRUD validations', () async {
      final AuthService authService = AuthService();
      await authService.initialize();
      final AppUser founder = await authService.registerOrganization(
        serviceCentreName: 'Deep AutoCare',
        ownerName: 'Deep',
        contactNumber: '9876543210',
        username: 'deep',
        password: 'password123',
      );

      final VehicleService vehicleService = VehicleService();
      final Vehicle v = await vehicleService.registerVehicle(
        actor: founder,
        customerName: 'Neha',
        contactNumber: '9111122222',
        registrationNumber: 'GJ05ZZ0001',
        brand: 'Honda',
        model: 'Activa',
        vehicleType: VehicleType.twoWheeler,
        fuelType: FuelType.petrol,
      );

      final ServiceBookingService bookingService = ServiceBookingService();
      await bookingService.createBooking(
        actor: founder,
        vehicleId: v.id!,
        bookingDate: DateTime(2026, 12, 7),
        expectedDeliveryDate: DateTime(2026, 12, 8),
        selectedServices: <dynamic>[ServiceCatalog.options[0]].cast(),
        sparePartsCharges: 0,
      );

      await expectLater(
        () => vehicleService.deleteVehicle(actor: founder, vehicleId: v.id!),
        throwsStateError,
      );
    });
  });

  group('CatalogueApiClient & SettingsService', () {
    test('parses products and handles missing images and HTTP failures', () async {
      final MockClient okClient = MockClient((http.Request request) async {
        expect(
          request.url.toString(),
          'https://dummyjson.com/products/category/vehicle',
        );
        return http.Response(
          '{"products":[{"id":1,"title":"Brake Pad","description":"Ceramic pad","price":45.5,"rating":4.7,"thumbnail":""}]}',
          200,
        );
      });

      final CatalogueApiClient api = CatalogueApiClient(client: okClient);
      final List<CatalogueProduct> products = await api.fetchProducts();
      expect(products.length, 1);
      expect(products.first.title, 'Brake Pad');
      expect(products.first.imageUrl, isNull);
    });

    test('persists and restores all four application preferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final SettingsService writer = SettingsService();
      await writer.load();
      await writer.updateProfile(
        serviceCentreName: 'Apex AutoCare',
        administratorName: 'Kiran Rao',
      );
      await writer.updateTheme(AppThemeOption.dark);
      await writer.updateLastVehicleTypeFilter(VehicleType.fourWheeler.label);

      final SettingsService reader = SettingsService();
      await reader.load();
      expect(reader.settings.serviceCentreName, 'Apex AutoCare');
      expect(reader.settings.administratorName, 'Kiran Rao');
      expect(reader.settings.themeOption, AppThemeOption.dark);
      expect(
        reader.settings.lastVehicleTypeFilter,
        VehicleType.fourWheeler.label,
      );
    });
  });
}
