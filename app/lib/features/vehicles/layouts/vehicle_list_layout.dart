import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';
import '../models/vehicle.dart';
import '../widgets/vehicle_list_card.dart';

/// Layout rendering registered vehicles or an empty-state panel.
class VehicleListLayout extends StatelessWidget {
  const VehicleListLayout({
    super.key,
    required this.vehicles,
    required this.onViewHistory,
    this.onEdit,
    this.onDelete,
  });

  final List<Vehicle> vehicles;
  final ValueChanged<Vehicle> onViewHistory;
  final ValueChanged<Vehicle>? onEdit;
  final ValueChanged<Vehicle>? onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    if (vehicles.isEmpty) {
      return AppInfoPanel(
        child: Column(
          children: <Widget>[
            Icon(
              Icons.directions_car_outlined,
              size: AppSpacing.s32,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.s8),
            Text(
              'No vehicles found',
              style: AppTypography.sectionHeading.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            Text(
              'Register a vehicle or adjust your search and filter.',
              textAlign: TextAlign.center,
              style: AppTypography.metadata.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: vehicles.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.controlGap),
      itemBuilder: (BuildContext context, int index) {
        final Vehicle vehicle = vehicles[index];
        return VehicleListCard(
          vehicle: vehicle,
          onViewHistory: () => onViewHistory(vehicle),
          onEdit: onEdit == null ? null : () => onEdit!(vehicle),
          onDelete: onDelete == null ? null : () => onDelete!(vehicle),
        );
      },
    );
  }
}
