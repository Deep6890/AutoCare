import 'package:flutter/material.dart';

import 'package:app/features/service_booking/models/payment_status.dart';
import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Filter layout for completed Service History records.
class HistorySectionLayout extends StatelessWidget {
  const HistorySectionLayout({
    super.key,
    required this.searchController,
    required this.selectedPaymentStatus,
    required this.filteredVehicle,
    required this.onSearchChanged,
    required this.onPaymentStatusSelected,
    required this.onClearVehicleFilter,
  });

  final TextEditingController searchController;
  final PaymentStatus? selectedPaymentStatus;
  final Vehicle? filteredVehicle;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<PaymentStatus?> onPaymentStatusSelected;
  final VoidCallback onClearVehicleFilter;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppSearchField(
          controller: searchController,
          hintText: 'Search completed history by registration...',
          onChanged: onSearchChanged,
        ),
        if (filteredVehicle != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: InputChip(
              label: Text(
                'Vehicle History: ${filteredVehicle!.registrationNumber}',
              ),
              onDeleted: onClearVehicleFilter,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.s12),
        Text(
          'Payment Status',
          style: AppTypography.metadata.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.s4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              AppCategoryChip(
                label: 'All',
                selected: selectedPaymentStatus == null,
                onTap: () => onPaymentStatusSelected(null),
              ),
              for (final PaymentStatus status in PaymentStatus.values) ...<Widget>[
                const SizedBox(width: AppSpacing.s8),
                AppCategoryChip(
                  label: status.label,
                  selected: selectedPaymentStatus == status,
                  onTap: () => onPaymentStatusSelected(status),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
