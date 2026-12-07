import 'package:flutter/material.dart';

import 'package:app/theme/theme.dart';

/// Full-height pill primary or secondary neumorphic action button following `app/degine.md`.
class AppPrimaryButton extends StatelessWidget {
  const AppPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isSecondary = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isSecondary;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          Icon(icon, size: AppDimensions.iconSize),
          const SizedBox(width: AppSpacing.s8),
        ],
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    final Widget button = isSecondary
        ? OutlinedButton(onPressed: onPressed, child: content)
        : FilledButton(onPressed: onPressed, child: content);

    final Widget decorated = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.pill,
        boxShadow: onPressed == null
            ? AppShadows.none
            : AppShadows.softForBrightness(theme.brightness),
      ),
      child: button,
    );

    if (!expand) {
      return decorated;
    }

    return SizedBox(
      width: double.infinity,
      height: AppDimensions.primaryActionHeight,
      child: decorated,
    );
  }
}
