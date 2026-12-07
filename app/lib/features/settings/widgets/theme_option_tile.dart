import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';
import '../models/app_theme_option.dart';

/// Tactile neumorphic theme preset tile with live color swatch preview.
class ThemeOptionTile extends StatelessWidget {
  const ThemeOptionTile({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final AppThemeOption option;
  final bool selected;
  final VoidCallback onTap;

  Color get _swatchColor => switch (option) {
        AppThemeOption.lime => AppColors.background,
        AppThemeOption.cream => AppColors.backgroundLight,
        AppThemeOption.dark => AppColors.primaryText,
      };

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color background = selected ? colors.primary : colors.surface;
    final Color foreground = selected ? colors.onPrimary : colors.onSurface;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.panel,
        border: Border.all(
          color: selected ? colors.primary : colors.outline,
          width: AppDimensions.borderWidth,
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
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s12,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    width: AppSpacing.s20,
                    height: AppSpacing.s20,
                    decoration: BoxDecoration(
                      color: _swatchColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: foreground.withValues(alpha: 0.35),
                        width: AppDimensions.borderWidth,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    option.label,
                    style: AppTypography.buttonLabel.copyWith(color: foreground),
                  ),
                  if (selected) ...<Widget>[
                    const SizedBox(width: AppSpacing.s8),
                    Icon(
                      Icons.check_circle_rounded,
                      size: AppSpacing.s16,
                      color: foreground,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
