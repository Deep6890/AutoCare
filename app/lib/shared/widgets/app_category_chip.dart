import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Pill-shaped selectable neumorphic category/filter chip following `app/degine.md`.
class AppCategoryChip extends StatelessWidget {
  const AppCategoryChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color background = selected ? colors.primary : colors.surface;
    final Color foreground = selected ? colors.onPrimary : colors.onSurface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      height: AppDimensions.chipHeight,
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pill,
        border: selected
            ? null
            : Border.all(
                color: colors.outline,
                width: AppDimensions.borderWidth,
              ),
        boxShadow: selected
            ? AppShadows.neumorphicPressed
            : AppShadows.softForBrightness(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.pill,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.pill,
            onTap: onTap,
            child: Padding(
              padding: AppSpacing.chipInsets,
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: AppTypography.buttonLabel.copyWith(color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
