import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Surface-colored neumorphic information panel following `app/degine.md`.
class AppInfoPanel extends StatelessWidget {
  const AppInfoPanel({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.panelInsets,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.panel,
        border: Border.all(
          color: colors.outline,
          width: AppDimensions.borderWidth,
        ),
        boxShadow: AppShadows.forBrightness(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.panel,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
