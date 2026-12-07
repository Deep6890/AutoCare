import 'package:flutter/material.dart';

import 'package:app/features/auth/models/app_user.dart';
import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/features/vehicles/services/vehicle_service.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../data/service_catalog.dart';
import '../layouts/booking_form_layout.dart';
import '../models/billing_breakdown.dart';
import '../models/service_booking.dart';
import '../models/service_item_option.dart';
import '../services/billing_calculator.dart';
import '../services/service_booking_service.dart';
import '../widgets/billing_summary_card.dart';

/// Main Screen 3: Service Booking (vehicle selection, read-only history, estimate, creation).
class ServiceBookingScreen extends StatefulWidget {
  const ServiceBookingScreen({
    super.key,
    required this.currentUser,
    required this.vehicleService,
    required this.bookingService,
    required this.refreshSignal,
    required this.onBookingCreated,
    required this.onGoToVehicles,
  });

  final AppUser currentUser;
  final VehicleService vehicleService;
  final ServiceBookingService bookingService;
  final int refreshSignal;
  final VoidCallback onBookingCreated;
  final VoidCallback onGoToVehicles;

  @override
  State<ServiceBookingScreen> createState() => _ServiceBookingScreenState();
}

class _ServiceBookingScreenState extends State<ServiceBookingScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _sparePartsController =
      TextEditingController(text: '0');

  List<Vehicle> _vehicles = const <Vehicle>[];
  Set<int> _activeVehicleIds = const <int>{};
  Vehicle? _selectedVehicle;
  List<ServiceBooking> _previousBookings = const <ServiceBooking>[];
  DateTime _bookingDate = DateTime.now();
  DateTime _expectedDeliveryDate =
      DateTime.now().add(const Duration(days: 1));
  final Set<String> _selectedServiceCodes = <String>{};
  bool _isLoading = true;
  bool _isHistoryLoading = false;
  bool _isSubmitting = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void didUpdateWidget(covariant ServiceBookingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshSignal != widget.refreshSignal ||
        oldWidget.currentUser.organizationId !=
            widget.currentUser.organizationId) {
      _loadData();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _sparePartsController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final String orgId = widget.currentUser.organizationId;
      final List<Vehicle> list = await widget.vehicleService.getVehicles(
        organizationId: orgId,
        searchQuery: _searchController.text,
      );
      final Set<int> activeIds =
          await widget.bookingService.getActiveVehicleIds(organizationId: orgId);
      if (!mounted) {
        return;
      }

      Vehicle? resolvedSelection;
      if (_selectedVehicle != null) {
        resolvedSelection = list
            .where((Vehicle v) => v.id == _selectedVehicle!.id)
            .firstOrNull;
      }
      resolvedSelection ??= list.firstOrNull;

      setState(() {
        _vehicles = list;
        _activeVehicleIds = activeIds;
        _selectedVehicle = resolvedSelection;
      });

      await _loadSelectedVehicleHistory(resolvedSelection);
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadSelectedVehicleHistory(Vehicle? vehicle) async {
    if (vehicle?.id == null) {
      if (mounted) {
        setState(() {
          _previousBookings = const <ServiceBooking>[];
          _isHistoryLoading = false;
        });
      }
      return;
    }

    setState(() {
      _isHistoryLoading = true;
    });
    try {
      final List<ServiceBooking> history =
          await widget.bookingService.getVehicleHistory(
        vehicle!.id!,
        organizationId: widget.currentUser.organizationId,
      );
      if (mounted) {
        setState(() {
          _previousBookings = history;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isHistoryLoading = false;
        });
      }
    }
  }

  List<ServiceItemOption> get _selectedServices => ServiceCatalog.options
      .where((ServiceItemOption o) => _selectedServiceCodes.contains(o.code))
      .toList();

  double get _sparePartsAmount =>
      double.tryParse(_sparePartsController.text.trim()) ?? 0.0;

  BillingBreakdown? get _billingPreview {
    final Vehicle? vehicle = _selectedVehicle;
    if (vehicle == null) {
      return null;
    }
    return BillingCalculator.calculate(
      vehicleType: vehicle.vehicleType,
      selectedServices: _selectedServices,
      sparePartsCharges: _sparePartsAmount,
    );
  }

  Future<void> _pickDate({required bool isBooking}) async {
    final DateTime initial = isBooking ? _bookingDate : _expectedDeliveryDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) {
      return;
    }
    setState(() {
      if (isBooking) {
        _bookingDate = picked;
        if (_expectedDeliveryDate.isBefore(_bookingDate)) {
          _expectedDeliveryDate = _bookingDate;
        }
      } else {
        _expectedDeliveryDate = picked;
      }
    });
  }

  Future<void> _submitBooking() async {
    final Vehicle? vehicle = _selectedVehicle;
    if (vehicle == null || vehicle.id == null) {
      _showMessage('Please select a registered vehicle.');
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.bookingService.createBooking(
        actor: widget.currentUser,
        vehicleId: vehicle.id!,
        bookingDate: _bookingDate,
        expectedDeliveryDate: _expectedDeliveryDate,
        selectedServices: _selectedServices,
        sparePartsCharges: _sparePartsAmount,
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _selectedServiceCodes.clear();
        _sparePartsController.text = '0';
      });
      await _loadData();
      widget.onBookingCreated();
      _showMessage(
        'Booking created for ${vehicle.registrationNumber} and sent to Billing.',
      );
    } on ArgumentError catch (e) {
      _showMessage(e.message?.toString() ?? 'Invalid booking input.');
    } on StateError catch (e) {
      _showMessage(e.message);
    } catch (e) {
      _showMessage('Failed to create booking: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final BillingBreakdown? billing = _billingPreview;
    final bool hasActiveSelected = _selectedVehicle?.id != null &&
        _activeVehicleIds.contains(_selectedVehicle!.id);
    final bool canCreateBookings =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canCreateBookings;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s16,
        ),
        children: <Widget>[
          AppScreenHeader(
            title: 'Service Booking',
            subtitle: 'Select a vehicle, review history & confirm booking',
            actions: <Widget>[
              AppCircleIconButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Reload vehicles',
                onPressed: _isLoading ? null : _loadData,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          if (!canCreateBookings)
            AppInfoPanel(
              child: Text(
                'You do not have permission to create new service bookings. Contact the Founder.',
                style: AppTypography.bodyText.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_loadError != null)
            AppInfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    _loadError!,
                    style: AppTypography.bodyText.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppPrimaryButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: _loadData,
                  ),
                ],
              ),
            )
          else ...<Widget>[
            BookingFormLayout(
              vehicles: _vehicles,
              activeVehicleIds: _activeVehicleIds,
              selectedVehicle: _selectedVehicle,
              previousBookings: _previousBookings,
              isHistoryLoading: _isHistoryLoading,
              searchController: _searchController,
              bookingDate: _bookingDate,
              expectedDeliveryDate: _expectedDeliveryDate,
              selectedServiceCodes: _selectedServiceCodes,
              sparePartsController: _sparePartsController,
              onSearchChanged: (_) => _loadData(),
              onVehicleSelected: (Vehicle vehicle) {
                setState(() {
                  _selectedVehicle = vehicle;
                });
                _loadSelectedVehicleHistory(vehicle);
              },
              onPickBookingDate: () => _pickDate(isBooking: true),
              onPickDeliveryDate: () => _pickDate(isBooking: false),
              onToggleService: (ServiceItemOption option, bool selected) {
                setState(() {
                  if (selected) {
                    _selectedServiceCodes.add(option.code);
                  } else {
                    _selectedServiceCodes.remove(option.code);
                  }
                });
              },
              onSparePartsChanged: (_) => setState(() {}),
              onGoToVehicles: widget.onGoToVehicles,
            ),
            if (billing != null && _selectedVehicle != null) ...<Widget>[
              const SizedBox(height: AppSpacing.s16),
              BillingSummaryCard(billing: billing),
              const SizedBox(height: AppSpacing.s16),
              AppPrimaryButton(
                label: _isSubmitting
                    ? 'Creating Booking...'
                    : (hasActiveSelected
                        ? 'Active Booking Exists for Vehicle'
                        : 'Confirm Booking'),
                icon: Icons.check_rounded,
                onPressed: (_isSubmitting || hasActiveSelected)
                    ? null
                    : _submitBooking,
              ),
            ],
          ],
        ],
      ),
    );
  }
}
