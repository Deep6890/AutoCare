import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Compact rounded pill badge for service and payment statuses.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.emphasized = false,
    this.accent = false,
  });

  final String label;
  final bool emphasized;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    final Color background;
    final Color foreground;
    if (emphasized) {
      background = colors.primary;
      foreground = colors.onPrimary;
    } else if (accent) {
      background = colors.secondary;
      foreground = AppColors.primaryText;
    } else {
      background = colors.surfaceContainerLowest;
      foreground = colors.onSurface;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
      ),
      child: Text(
        label,
        style: AppTypography.metadata.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
