import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:app/app.dart';
import 'package:app/core/database/database.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/catalogue/data/catalogue_api_client.dart';
import 'package:app/features/catalogue/services/catalogue_service.dart';
import 'package:app/features/settings/services/settings_service.dart';

Future<void> _pumpWithRealAsync(WidgetTester tester) async {
  for (int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
  }
  await tester.pump();
}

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

  testWidgets('supports organization gate, 6-screen navigation, and logout/login flow', (
    WidgetTester tester,
  ) async {
    late SettingsService settingsService;
    late AuthService authService;

    await tester.runAsync(() async {
      settingsService = SettingsService();
      authService = AuthService();
      await settingsService.load();
      await authService.initialize();
      await DatabaseConnection.instance.database;
    });

    final CatalogueService catalogueService = CatalogueService(
      apiClient: CatalogueApiClient(
        client: MockClient(
          (_) async => http.Response(
            '{"products":[{"id":1,"title":"Alloy Wheel","description":"17-inch alloy","price":199.0,"rating":4.8,"thumbnail":""}]}',
            200,
          ),
        ),
      ),
    );

    await tester.pumpWidget(
      AutoCareApp(
        settingsService: settingsService,
        authService: authService,
        catalogueService: catalogueService,
      ),
    );
    await _pumpWithRealAsync(tester);

    // First launch shows Organization Setup.
    expect(find.text('Organization Setup'), findsOneWidget);

    await tester.runAsync(() async {
      await authService.registerOrganization(
        serviceCentreName: 'Deep AutoCare',
        ownerName: 'Deep',
        contactNumber: '9876543210',
        username: 'deep',
        password: 'password123',
      );
    });
    await _pumpWithRealAsync(tester);

    // Screen 1: Dashboard
    expect(find.text('Total Revenue Collected'), findsOneWidget);
    expect(find.text('Deep AutoCare'), findsOneWidget);

    // Screen 2: Vehicle Management
    await tester.tap(find.byIcon(Icons.directions_car_outlined).last);
    await _pumpWithRealAsync(tester);
    expect(find.text('Vehicle Management'), findsOneWidget);

    // Screen 3: Service Booking
    await tester.tap(find.byIcon(Icons.build_outlined).last);
    await _pumpWithRealAsync(tester);
    expect(find.text('Service Booking'), findsOneWidget);

    // Screen 4: Billing & Service History
    await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
    await _pumpWithRealAsync(tester);
    expect(find.text('Billing & Pending'), findsWidgets);
    expect(find.text('Service History'), findsOneWidget);

    // Screen 5: Product Catalogue
    await tester.tap(find.byIcon(Icons.storefront_outlined).last);
    await _pumpWithRealAsync(tester);
    expect(find.text('Product Catalogue'), findsOneWidget);
    expect(find.text('Alloy Wheel'), findsOneWidget);

    // Screen 6: Settings
    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await _pumpWithRealAsync(tester);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Manage Employees & Permissions'), findsOneWidget);

    // Logout transitions cleanly to LoginScreen.
    await tester.runAsync(() async {
      await authService.logout();
    });
    await _pumpWithRealAsync(tester);
    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Deep AutoCare'), findsOneWidget);
  });
}
