import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../data/service_catalog.dart';
import '../models/service_booking.dart';
import '../models/service_item_option.dart';
import '../widgets/booking_vehicle_selector_card.dart';
import '../widgets/service_checkbox_tile.dart';
import '../widgets/vehicle_previous_history_panel.dart';

/// Form layout for searching/selecting a vehicle, reviewing read-only history,
/// and composing a new service booking without status/completion controls.
class BookingFormLayout extends StatelessWidget {
  const BookingFormLayout({
    super.key,
    required this.vehicles,
    required this.activeVehicleIds,
    required this.selectedVehicle,
    required this.previousBookings,
    required this.isHistoryLoading,
    required this.searchController,
    required this.bookingDate,
    required this.expectedDeliveryDate,
    required this.selectedServiceCodes,
    required this.sparePartsController,
    required this.onSearchChanged,
    required this.onVehicleSelected,
    required this.onPickBookingDate,
    required this.onPickDeliveryDate,
    required this.onToggleService,
    required this.onSparePartsChanged,
    required this.onGoToVehicles,
  });

  final List<Vehicle> vehicles;
  final Set<int> activeVehicleIds;
  final Vehicle? selectedVehicle;
  final List<ServiceBooking> previousBookings;
  final bool isHistoryLoading;
  final TextEditingController searchController;
  final DateTime bookingDate;
  final DateTime expectedDeliveryDate;
  final Set<String> selectedServiceCodes;
  final TextEditingController sparePartsController;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<Vehicle> onVehicleSelected;
  final VoidCallback onPickBookingDate;
  final VoidCallback onPickDeliveryDate;
  final void Function(ServiceItemOption option, bool selected) onToggleService;
  final ValueChanged<String> onSparePartsChanged;
  final VoidCallback onGoToVehicles;

  String _formatDate(DateTime date) {
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isSearching = searchController.text.trim().isNotEmpty;

    if (vehicles.isEmpty && !isSearching) {
      return AppInfoPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'No Registered Vehicles',
              style: AppTypography.sectionHeading.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Register a customer vehicle first before creating a service booking.',
              style: AppTypography.bodyText.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
            AppPrimaryButton(
              label: 'Register Vehicle',
              icon: Icons.directions_car_outlined,
              onPressed: onGoToVehicles,
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppInfoPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '1. Select Registered Vehicle',
                style: AppTypography.sectionHeading.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              AppSearchField(
                controller: searchController,
                hintText: 'Search by registration, customer, brand, or model...',
                onChanged: onSearchChanged,
              ),
              const SizedBox(height: AppSpacing.s12),
              if (vehicles.isEmpty)
                Text(
                  'No registered vehicles match your search.',
                  style: AppTypography.metadata.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 260),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: vehicles.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.s8),
                    itemBuilder: (BuildContext context, int index) {
                      final Vehicle vehicle = vehicles[index];
                      final bool isSelected = selectedVehicle?.id == vehicle.id;
                      final bool isActive =
                          vehicle.id != null && activeVehicleIds.contains(vehicle.id);
                      return BookingVehicleSelectorCard(
                        vehicle: vehicle,
                        selected: isSelected,
                        hasActiveBooking: isActive,
                        onTap: () => onVehicleSelected(vehicle),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        if (selectedVehicle != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s16),
          VehiclePreviousHistoryPanel(
            vehicle: selectedVehicle!,
            previousBookings: previousBookings,
            isLoading: isHistoryLoading,
          ),
          const SizedBox(height: AppSpacing.s16),
          AppInfoPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '2. New Service Booking (${selectedVehicle!.vehicleType.label})',
                  style: AppTypography.sectionHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.s12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onPickBookingDate,
                        icon: const Icon(
                          Icons.calendar_today_outlined,
                          size: AppDimensions.iconSize,
                        ),
                        label: Text('Book: ${_formatDate(bookingDate)}'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onPickDeliveryDate,
                        icon: const Icon(
                          Icons.event_available_outlined,
                          size: AppDimensions.iconSize,
                        ),
                        label: Text('Due: ${_formatDate(expectedDeliveryDate)}'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.s12),
                for (final ServiceItemOption option in ServiceCatalog.options)
                  ServiceCheckboxTile(
                    option: option,
                    vehicleType: selectedVehicle!.vehicleType,
                    selected: selectedServiceCodes.contains(option.code),
                    onChanged: (bool value) => onToggleService(option, value),
                  ),
                const SizedBox(height: AppSpacing.s12),
                TextField(
                  controller: sparePartsController,
                  onChanged: onSparePartsChanged,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Additional Spare Parts Charges (₹)',
                    hintText: '0',
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
