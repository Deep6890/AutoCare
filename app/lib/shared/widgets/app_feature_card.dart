import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Prominent lime-accent neumorphic feature card following `app/degine.md`.
class AppFeatureCard extends StatelessWidget {
  const AppFeatureCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.panelInsets,
    this.highlighted = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color cardColor =
        highlighted ? colors.secondaryContainer : colors.secondary;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: AppRadius.largeCard,
        border: Border.all(
          color: colors.outline,
          width: AppDimensions.borderWidth,
        ),
        boxShadow: AppShadows.forBrightness(theme.brightness),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.largeCard,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: padding,
              child: IconTheme(
                data: const IconThemeData(
                  color: AppColors.primaryText,
                  size: AppDimensions.iconSize,
                ),
                child: DefaultTextStyle.merge(
                  style: AppTypography.bodyText.copyWith(
                    color: AppColors.primaryText,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
