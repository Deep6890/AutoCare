import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/vehicle.dart';

/// Atomic card displaying a registered vehicle and its owner details.
class VehicleListCard extends StatelessWidget {
  const VehicleListCard({
    super.key,
    required this.vehicle,
    required this.onViewHistory,
    this.onEdit,
    this.onDelete,
  });

  final Vehicle vehicle;
  final VoidCallback onViewHistory;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AppInfoPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  vehicle.registrationNumber,
                  style: AppTypography.sectionHeading.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppStatusBadge(
                label: vehicle.vehicleType.label,
                accent: true,
              ),
              const SizedBox(width: AppSpacing.s8),
              AppStatusBadge(label: vehicle.fuelType.label),
            ],
          ),
          const SizedBox(height: AppSpacing.s8),
          Text(
            '${vehicle.brand} ${vehicle.model}',
            style: AppTypography.bodyText.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            '${vehicle.customerName}  •  ${vehicle.contactNumber}',
            style: AppTypography.metadata.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              TextButton.icon(
                onPressed: onViewHistory,
                icon: const Icon(
                  Icons.history_rounded,
                  size: AppDimensions.iconSize,
                ),
                label: const Text('History'),
              ),
              if (onEdit != null) ...<Widget>[
                const SizedBox(width: AppSpacing.s4),
                IconButton(
                  tooltip: 'Edit vehicle',
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: AppDimensions.iconSize,
                    color: colors.onSurface,
                  ),
                ),
              ],
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete vehicle',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: AppDimensions.iconSize,
                    color: colors.error,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
