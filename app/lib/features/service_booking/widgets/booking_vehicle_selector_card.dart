import 'package:flutter/material.dart';

import 'package:app/features/vehicles/models/vehicle.dart';
import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Selectable neumorphic vehicle card inside the Service Booking vehicle picker.
class BookingVehicleSelectorCard extends StatelessWidget {
  const BookingVehicleSelectorCard({
    super.key,
    required this.vehicle,
    required this.selected,
    required this.hasActiveBooking,
    required this.onTap,
  });

  final Vehicle vehicle;
  final bool selected;
  final bool hasActiveBooking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: selected ? colors.secondaryContainer : colors.surface,
        borderRadius: AppRadius.panel,
        border: Border.all(
          color: selected ? colors.primary : colors.outline,
          width: selected ? 1.5 : AppDimensions.borderWidth,
        ),
        boxShadow: selected
            ? AppShadows.neumorphicPressed
            : AppShadows.softForBrightness(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.panel,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s16),
              child: Row(
                children: <Widget>[
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: AppDimensions.iconSize,
                    color: selected
                        ? AppColors.primaryText
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                vehicle.registrationNumber,
                                style: AppTypography.sectionHeading.copyWith(
                                  color: selected
                                      ? AppColors.primaryText
                                      : colors.onSurface,
                                ),
                              ),
                            ),
                            AppStatusBadge(
                              label: vehicle.vehicleType.label,
                              accent: !selected,
                              emphasized: selected,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          '${vehicle.brand} ${vehicle.model}  •  ${vehicle.fuelType.label}',
                          style: AppTypography.bodyText.copyWith(
                            color: selected
                                ? AppColors.primaryText
                                : colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          '${vehicle.customerName}  •  ${vehicle.contactNumber}',
                          style: AppTypography.metadata.copyWith(
                            color: selected
                                ? AppColors.primaryText.withValues(alpha: 0.78)
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        if (hasActiveBooking) ...<Widget>[
                          const SizedBox(height: AppSpacing.s8),
                          const AppStatusBadge(
                            label: 'Active Booking in Progress',
                            emphasized: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
