import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Application typography roles and [TextTheme] defined in `app/degine.md`.
abstract final class AppTypography {
  /// Primary geometric sans-serif font family.
  static const String fontFamily = 'Poppins';

  /// Main screen heading: 32–36 px, weight 700, compact line height.
  static const TextStyle mainScreenHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 34,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.primaryText,
  );

  /// Card heading: 24–28 px, weight 600–700, compact line height.
  static const TextStyle cardHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.primaryText,
  );

  /// Screen/header title: 18–20 px, weight 600, compact line height.
  static const TextStyle screenTitle = TextStyle(
    fontFamily: fontFamily,
    fontSize: 19,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.primaryText,
  );

  /// Section heading: 17–19 px, weight 600, compact line height.
  static const TextStyle sectionHeading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.primaryText,
  );

  /// Button and chip label: 13–15 px, weight 500–600, compact line height.
  static const TextStyle buttonLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0,
    color: AppColors.primaryText,
  );

  /// Body text: 13–14 px, weight 400, 1.4–1.5 line height.
  static const TextStyle bodyText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    letterSpacing: 0,
    color: AppColors.primaryText,
  );

  /// Metadata / supporting caption: 11–12 px, weight 400, 1.4–1.5 line height.
  static const TextStyle metadata = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0,
    color: AppColors.mutedText,
  );

  /// Material [TextTheme] mapped directly to the design system roles.
  static TextTheme get textTheme => const TextTheme(
        displayLarge: mainScreenHeading,
        headlineLarge: mainScreenHeading,
        headlineMedium: cardHeading,
        titleLarge: screenTitle,
        titleMedium: sectionHeading,
        bodyLarge: bodyText,
        bodyMedium: bodyText,
        bodySmall: metadata,
        labelLarge: buttonLabel,
        labelMedium: buttonLabel,
        labelSmall: metadata,
      );
}
