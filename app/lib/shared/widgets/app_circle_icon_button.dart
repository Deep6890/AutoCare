import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Circular 48 px neumorphic icon button following `app/degine.md`.
class AppCircleIconButton extends StatelessWidget {
  const AppCircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.isActive = false,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color background = isActive ? colors.primary : colors.surface;
    final Color foreground = isActive ? colors.onPrimary : colors.onSurface;

    return Tooltip(
      message: tooltip ?? '',
      child: Container(
        width: AppDimensions.iconButtonSize,
        height: AppDimensions.iconButtonSize,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          border: Border.all(
            color: colors.outline,
            width: AppDimensions.borderWidth,
          ),
          boxShadow: isActive
              ? AppShadows.neumorphicPressed
              : AppShadows.softForBrightness(theme.brightness),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Icon(
              icon,
              size: AppDimensions.iconSize,
              color: onPressed == null
                  ? foreground.withValues(alpha: 0.4)
                  : foreground,
            ),
          ),
        ),
      ),
    );
  }
}
