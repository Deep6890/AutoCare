import 'package:flutter/material.dart';

import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/auth/models/organization.dart';
import 'package:app/features/auth/screens/login_screen.dart';
import 'package:app/features/auth/screens/organization_registration_screen.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/catalogue/services/catalogue_service.dart';
import 'package:app/features/dashboard/services/dashboard_service.dart';
import 'package:app/features/service_booking/services/service_booking_service.dart';
import 'package:app/features/service_history/services/service_history_service.dart';
import 'package:app/features/settings/models/app_theme_option.dart';
import 'package:app/features/settings/services/settings_service.dart';
import 'package:app/features/vehicles/services/vehicle_service.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Root AutoCare application widget wired to auth, organization isolation,
/// theme preferences, and the six main screens.
class AutoCareApp extends StatefulWidget {
  const AutoCareApp({
    super.key,
    required this.settingsService,
    required this.authService,
    this.activityService,
    this.dashboardService,
    this.vehicleService,
    this.bookingService,
    this.historyService,
    this.catalogueService,
  });

  final SettingsService settingsService;
  final AuthService authService;
  final ActivityService? activityService;
  final DashboardService? dashboardService;
  final VehicleService? vehicleService;
  final ServiceBookingService? bookingService;
  final ServiceHistoryService? historyService;
  final CatalogueService? catalogueService;

  @override
  State<AutoCareApp> createState() => _AutoCareAppState();
}

class _AutoCareAppState extends State<AutoCareApp> {
  late final ActivityService _activityService;
  late final DashboardService _dashboardService;
  late final VehicleService _vehicleService;
  late final ServiceBookingService _bookingService;
  late final ServiceHistoryService _historyService;
  late final CatalogueService _catalogueService;

  @override
  void initState() {
    super.initState();
    _activityService = widget.activityService ?? ActivityService();
    _dashboardService = widget.dashboardService ?? DashboardService();
    _vehicleService = widget.vehicleService ??
        VehicleService(activityService: _activityService);
    _bookingService = widget.bookingService ??
        ServiceBookingService(activityService: _activityService);
    _historyService = widget.historyService ??
        ServiceHistoryService(activityService: _activityService);
    _catalogueService = widget.catalogueService ?? CatalogueService();
  }

  ThemeData _resolveTheme(AppThemeOption option) {
    return switch (option) {
      AppThemeOption.lime => AppTheme.light,
      AppThemeOption.cream => AppTheme.cream,
      AppThemeOption.dark => AppTheme.dark,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[
        widget.settingsService,
        widget.authService,
      ]),
      builder: (BuildContext context, _) {
        final Organization? organization = widget.authService.organization;
        final AppUser? currentUser = widget.authService.currentUser;

        final Widget home;
        if (organization == null) {
          home = OrganizationRegistrationScreen(
            authService: widget.authService,
            onRegistered: (String centreName, String ownerName) async {
              await widget.settingsService.updateProfile(
                serviceCentreName: centreName,
                administratorName: ownerName,
              );
            },
          );
        } else if (currentUser == null) {
          home = LoginScreen(
            authService: widget.authService,
            organization: organization,
          );
        } else {
          home = MainNavigationShell(
            key: ValueKey<String>('${organization.id}_${currentUser.id}'),
            organization: organization,
            currentUser: currentUser,
            authService: widget.authService,
            activityService: _activityService,
            settingsService: widget.settingsService,
            dashboardService: _dashboardService,
            vehicleService: _vehicleService,
            bookingService: _bookingService,
            historyService: _historyService,
            catalogueService: _catalogueService,
          );
        }

        return MaterialApp(
          title: 'AutoCare',
          debugShowCheckedModeBanner: false,
          theme: _resolveTheme(widget.settingsService.settings.themeOption),
          home: home,
        );
      },
    );
  }
}
