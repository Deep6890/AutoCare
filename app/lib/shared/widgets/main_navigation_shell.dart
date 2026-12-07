import 'package:flutter/material.dart';

import 'package:app/features/activity/services/activity_service.dart';
import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/auth/models/organization.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/catalogue/screens/product_catalogue_screen.dart';
import 'package:app/features/catalogue/services/catalogue_service.dart';
import 'package:app/features/dashboard/models/dashboard_metrics.dart';
import 'package:app/features/dashboard/screens/dashboard_screen.dart';
import 'package:app/features/dashboard/services/dashboard_service.dart';
import 'package:app/features/service_booking/screens/service_booking_screen.dart';
import 'package:app/features/service_booking/services/service_booking_service.dart';
import 'package:app/features/service_history/screens/service_history_screen.dart';
import 'package:app/features/service_history/services/service_history_service.dart';
import 'package:app/features/settings/screens/settings_screen.dart';
import 'package:app/features/settings/services/settings_service.dart';
import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/features/vehicles/screens/vehicle_management_screen.dart';
import 'package:app/features/vehicles/services/vehicle_service.dart';
import 'app_bottom_nav_bar.dart';
import 'app_nav_item.dart';

/// Persistent navigation shell hosting the exact six AutoCare main screens.
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({
    super.key,
    required this.organization,
    required this.currentUser,
    required this.authService,
    required this.activityService,
    required this.settingsService,
    required this.dashboardService,
    required this.vehicleService,
    required this.bookingService,
    required this.historyService,
    required this.catalogueService,
  });

  final Organization organization;
  final AppUser currentUser;
  final AuthService authService;
  final ActivityService activityService;
  final SettingsService settingsService;
  final DashboardService dashboardService;
  final VehicleService vehicleService;
  final ServiceBookingService bookingService;
  final ServiceHistoryService historyService;
  final CatalogueService catalogueService;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  static const List<AppNavItem> _navItems = <AppNavItem>[
    AppNavItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
    AppNavItem(icon: Icons.directions_car_outlined, label: 'Vehicles'),
    AppNavItem(icon: Icons.build_outlined, label: 'Book Service'),
    AppNavItem(icon: Icons.receipt_long_outlined, label: 'History & Billing'),
    AppNavItem(icon: Icons.storefront_outlined, label: 'Catalogue'),
    AppNavItem(icon: Icons.settings_outlined, label: 'Settings'),
  ];

  int _currentIndex = 0;
  int _vehiclesRefreshSignal = 0;
  int _bookingsRefreshSignal = 0;

  DashboardMetrics _metrics = DashboardMetrics.empty;
  bool _isDashboardLoading = true;
  String? _dashboardError;
  Vehicle? _historyFilterVehicle;

  @override
  void initState() {
    super.initState();
    _refreshDashboard();
  }

  Future<void> _refreshDashboard() async {
    setState(() {
      _isDashboardLoading = true;
      _dashboardError = null;
    });
    try {
      final DashboardMetrics loaded = await widget.dashboardService.loadMetrics(
        organizationId: widget.organization.id,
      );
      if (mounted) {
        setState(() {
          _metrics = loaded;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _dashboardError = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDashboardLoading = false;
        });
      }
    }
  }

  void _handleVehiclesChanged() {
    setState(() {
      _vehiclesRefreshSignal++;
    });
    _refreshDashboard();
  }

  void _handleBookingsChanged() {
    setState(() {
      _bookingsRefreshSignal++;
    });
    _refreshDashboard();
  }

  void _selectTab(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (index == 0) {
      _refreshDashboard();
    }
  }

  void _openVehicleHistory(Vehicle vehicle) {
    setState(() {
      _historyFilterVehicle = vehicle;
      _currentIndex = 3;
      _bookingsRefreshSignal++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = <Widget>[
      DashboardScreen(
        metrics: _metrics,
        organization: widget.organization,
        currentUser: widget.currentUser,
        isLoading: _isDashboardLoading,
        errorMessage: _dashboardError,
        onRefresh: _refreshDashboard,
        onLogout: widget.authService.logout,
        onOpenVehicles: () => _selectTab(1),
        onOpenBooking: () => _selectTab(2),
        onOpenHistory: () => _selectTab(3),
        onOpenCatalogue: () => _selectTab(4),
        onOpenSettings: () => _selectTab(5),
      ),
      VehicleManagementScreen(
        currentUser: widget.currentUser,
        vehicleService: widget.vehicleService,
        initialTypeFilter:
            widget.settingsService.settings.lastVehicleTypeFilter,
        onTypeFilterChanged:
            widget.settingsService.updateLastVehicleTypeFilter,
        onVehiclesChanged: _handleVehiclesChanged,
        onOpenVehicleHistory: _openVehicleHistory,
      ),
      ServiceBookingScreen(
        currentUser: widget.currentUser,
        vehicleService: widget.vehicleService,
        bookingService: widget.bookingService,
        refreshSignal: _vehiclesRefreshSignal + _bookingsRefreshSignal,
        onBookingCreated: _handleBookingsChanged,
        onGoToVehicles: () => _selectTab(1),
      ),
      ServiceHistoryScreen(
        currentUser: widget.currentUser,
        historyService: widget.historyService,
        refreshSignal: _bookingsRefreshSignal,
        filteredVehicle: _historyFilterVehicle,
        onClearVehicleFilter: () {
          setState(() {
            _historyFilterVehicle = null;
          });
        },
        onBookingsUpdated: _handleBookingsChanged,
      ),
      ProductCatalogueScreen(
        catalogueService: widget.catalogueService,
      ),
      SettingsScreen(
        settingsService: widget.settingsService,
        authService: widget.authService,
        activityService: widget.activityService,
        organization: widget.organization,
        currentUser: widget.currentUser,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: AppBottomNavBar(
          items: _navItems,
          currentIndex: _currentIndex,
          onSelected: _selectTab,
        ),
      ),
    );
  }
}
