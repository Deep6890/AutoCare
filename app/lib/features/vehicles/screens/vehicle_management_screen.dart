import 'package:flutter/material.dart';

import 'package:app/features/auth/models/app_user.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../layouts/vehicle_filter_bar.dart';
import '../layouts/vehicle_list_layout.dart';
import '../models/fuel_type.dart';
import '../models/vehicle.dart';
import '../models/vehicle_type.dart';
import '../services/vehicle_service.dart';
import '../widgets/vehicle_form_sheet.dart';

/// Main Screen 2: Customer and Vehicle Management (CRUD, search, filter).
class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({
    super.key,
    required this.currentUser,
    required this.vehicleService,
    required this.initialTypeFilter,
    required this.onTypeFilterChanged,
    required this.onVehiclesChanged,
    required this.onOpenVehicleHistory,
  });

  final AppUser currentUser;
  final VehicleService vehicleService;
  final String initialTypeFilter;
  final Future<void> Function(String filterLabel) onTypeFilterChanged;
  final VoidCallback onVehiclesChanged;
  final ValueChanged<Vehicle> onOpenVehicleHistory;

  @override
  State<VehicleManagementScreen> createState() =>
      _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Vehicle> _vehicles = const <Vehicle>[];
  VehicleType? _selectedType;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedType = _parseFilter(widget.initialTypeFilter);
    _loadVehicles();
  }

  @override
  void didUpdateWidget(covariant VehicleManagementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTypeFilter != widget.initialTypeFilter) {
      final VehicleType? updated = _parseFilter(widget.initialTypeFilter);
      if (updated != _selectedType) {
        _selectedType = updated;
        _loadVehicles();
      }
    }
    if (oldWidget.currentUser.organizationId !=
        widget.currentUser.organizationId) {
      _loadVehicles();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  VehicleType? _parseFilter(String label) {
    for (final VehicleType type in VehicleType.values) {
      if (type.label == label) {
        return type;
      }
    }
    return null;
  }

  Future<void> _loadVehicles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final List<Vehicle> result = await widget.vehicleService.getVehicles(
        organizationId: widget.currentUser.organizationId,
        searchQuery: _searchController.text,
        vehicleType: _selectedType,
      );
      if (mounted) {
        setState(() {
          _vehicles = result;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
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

  Future<void> _openForm({Vehicle? vehicle}) async {
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.largeCardValue),
        ),
      ),
      builder: (BuildContext context) {
        return VehicleFormSheet(
          initialVehicle: vehicle,
          onSave: ({
            required String customerName,
            required String contactNumber,
            required String registrationNumber,
            required String brand,
            required String model,
            required VehicleType vehicleType,
            required FuelType fuelType,
          }) async {
            if (vehicle == null) {
              await widget.vehicleService.registerVehicle(
                actor: widget.currentUser,
                customerName: customerName,
                contactNumber: contactNumber,
                registrationNumber: registrationNumber,
                brand: brand,
                model: model,
                vehicleType: vehicleType,
                fuelType: fuelType,
              );
            } else {
              await widget.vehicleService.updateVehicle(
                actor: widget.currentUser,
                vehicle: vehicle.copyWith(
                  customerName: customerName,
                  contactNumber: contactNumber,
                  registrationNumber: registrationNumber,
                  brand: brand,
                  model: model,
                  vehicleType: vehicleType,
                  fuelType: fuelType,
                ),
              );
            }
          },
        );
      },
    );

    if (saved == true) {
      await _loadVehicles();
      widget.onVehiclesChanged();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              vehicle == null
                  ? 'Vehicle registered successfully.'
                  : 'Vehicle details updated.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(Vehicle vehicle) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Vehicle'),
          content: Text(
            'Remove ${vehicle.registrationNumber} (${vehicle.brand} ${vehicle.model})? Vehicles with existing service history cannot be deleted.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || vehicle.id == null) {
      return;
    }

    try {
      await widget.vehicleService.deleteVehicle(
        actor: widget.currentUser,
        vehicleId: vehicle.id!,
      );
      await _loadVehicles();
      widget.onVehiclesChanged();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vehicle deleted.')),
        );
      }
    } on StateError catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canManage =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canManageVehicles;
    final bool canDelete =
        widget.currentUser.isFounder ||
        widget.currentUser.permissions.canDeleteRecords;

    return RefreshIndicator(
      onRefresh: _loadVehicles,
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
          vertical: AppSpacing.s16,
        ),
        children: <Widget>[
          AppScreenHeader(
            title: 'Vehicle Management',
            subtitle: '${_vehicles.length} matching vehicle(s)',
            actions: <Widget>[
              if (canManage)
                AppCircleIconButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Register vehicle',
                  isActive: true,
                  onPressed: () => _openForm(),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.s16),
          VehicleFilterBar(
            searchController: _searchController,
            selectedType: _selectedType,
            onSearchChanged: (_) => _loadVehicles(),
            onTypeSelected: (VehicleType? type) async {
              setState(() {
                _selectedType = type;
              });
              await widget.onTypeFilterChanged(type?.label ?? 'All');
              await _loadVehicles();
            },
          ),
          const SizedBox(height: AppSpacing.s16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            AppInfoPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    _errorMessage!,
                    style: AppTypography.bodyText.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  AppPrimaryButton(
                    label: 'Retry',
                    icon: Icons.refresh_rounded,
                    onPressed: _loadVehicles,
                  ),
                ],
              ),
            )
          else
            VehicleListLayout(
              vehicles: _vehicles,
              onViewHistory: widget.onOpenVehicleHistory,
              onEdit: canManage ? (Vehicle v) => _openForm(vehicle: v) : null,
              onDelete: canDelete ? _confirmDelete : null,
            ),
        ],
      ),
    );
  }
}
