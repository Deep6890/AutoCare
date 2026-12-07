import 'package:flutter/material.dart';

import 'package:app/shared/widgets/shared_widgets.dart';
import 'package:app/theme/theme.dart';

/// Atomic dashboard statistic card displaying a single dynamic metric.
class DashboardMetricCard extends StatelessWidget {
  const DashboardMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return AppInfoPanel(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon,
            size: AppDimensions.iconSize,
            color: colors.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.s12),
          Text(
            value,
            style: AppTypography.cardHeading.copyWith(color: colors.onSurface),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            label,
            style: AppTypography.metadata.copyWith(
              color: colors.onSurfaceVariant,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
