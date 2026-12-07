import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Rounded neumorphic search input field styled with theme tokens.
class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.pill,
        boxShadow: AppShadows.softForBrightness(theme.brightness),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: AppTypography.bodyText.copyWith(color: colors.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: Icon(
            Icons.search_outlined,
            size: AppDimensions.iconSize,
            color: colors.onSurfaceVariant,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                    onClear?.call();
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    size: AppDimensions.iconSize,
                    color: colors.onSurfaceVariant,
                  ),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: AppRadius.pill,
            borderSide: BorderSide(
              color: colors.outline,
              width: AppDimensions.borderWidth,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: AppRadius.pill,
            borderSide: BorderSide(
              color: colors.outline,
              width: AppDimensions.borderWidth,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: AppRadius.pill,
            borderSide: BorderSide(
              color: colors.primary,
              width: AppDimensions.borderWidth,
            ),
          ),
        ),
      ),
    );
  }
}
