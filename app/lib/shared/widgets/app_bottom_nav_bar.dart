import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';
import 'app_nav_item.dart';

/// Capsule-shaped neumorphic icon-only bottom navigation bar following `app/degine.md`.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        AppSpacing.s8,
        AppSpacing.screenHorizontal,
        AppSpacing.s12,
      ),
      child: Container(
        height: AppDimensions.bottomNavHeight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.pill,
          border: Border.all(
            color: colors.outline,
            width: AppDimensions.borderWidth,
          ),
          boxShadow: AppShadows.forBrightness(theme.brightness),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List<Widget>.generate(items.length, (int index) {
            final AppNavItem item = items[index];
            final bool selected = index == currentIndex;

            return Expanded(
              child: Tooltip(
                message: item.label,
                child: InkResponse(
                  onTap: () => onSelected(index),
                  radius: AppDimensions.iconButtonSize / 2,
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: AppDimensions.bottomNavHeight - AppSpacing.s8,
                      height: AppDimensions.bottomNavHeight - AppSpacing.s8,
                      decoration: BoxDecoration(
                        color: selected ? colors.primary : Colors.transparent,
                        shape: BoxShape.circle,
                        boxShadow: selected
                            ? AppShadows.softForBrightness(theme.brightness)
                            : AppShadows.none,
                      ),
                      child: Icon(
                        item.icon,
                        size: AppDimensions.iconSize,
                        color: selected ? colors.onPrimary : colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
