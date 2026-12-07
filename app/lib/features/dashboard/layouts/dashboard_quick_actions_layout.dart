import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Quick navigation actions connecting the dashboard to all core screens.
class DashboardQuickActionsLayout extends StatelessWidget {
  const DashboardQuickActionsLayout({
    super.key,
    required this.onOpenVehicles,
    required this.onOpenBooking,
    required this.onOpenHistory,
    required this.onOpenCatalogue,
  });

  final VoidCallback onOpenVehicles;
  final VoidCallback onOpenBooking;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenCatalogue;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Quick Actions',
          style: AppTypography.sectionHeading.copyWith(color: colors.onSurface),
        ),
        const SizedBox(height: AppSpacing.s12),
        AppPrimaryButton(
          label: 'New Service Booking',
          icon: Icons.build_outlined,
          onPressed: onOpenBooking,
        ),
        const SizedBox(height: AppSpacing.controlGap),
        Row(
          children: <Widget>[
            Expanded(
              child: AppPrimaryButton(
                label: 'Vehicles',
                icon: Icons.directions_car_outlined,
                isSecondary: true,
                onPressed: onOpenVehicles,
              ),
            ),
            const SizedBox(width: AppSpacing.controlGap),
            Expanded(
              child: AppPrimaryButton(
                label: 'History',
                icon: Icons.receipt_long_outlined,
                isSecondary: true,
                onPressed: onOpenHistory,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.controlGap),
        AppPrimaryButton(
          label: 'View Spare Parts Catalogue',
          icon: Icons.storefront_outlined,
          isSecondary: true,
          onPressed: onOpenCatalogue,
        ),
      ],
    );
  }
}
