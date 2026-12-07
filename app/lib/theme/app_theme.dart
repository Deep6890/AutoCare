import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimensions.dart';
import 'app_radius.dart';
import 'app_shadows.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Single-source-of-truth Flutter [ThemeData] configured from `app/degine.md`
/// with soft neumorphic elevation and surface shadows.
abstract final class AppTheme {
  /// Primary pale lime theme defined in `app/degine.md`.
  static ThemeData get light => _buildLightTheme(
        scaffoldBackground: AppColors.background,
        alternateSurface: AppColors.backgroundLight,
      );

  /// Alternate soft cream theme using `AppColors.backgroundLight`.
  static ThemeData get cream => _buildLightTheme(
        scaffoldBackground: AppColors.backgroundLight,
        alternateSurface: AppColors.background,
      );

  /// High-contrast dark theme built strictly from existing `AppColors` tokens.
  static ThemeData get dark => _buildDarkTheme();

  static ThemeData _buildLightTheme({
    required Color scaffoldBackground,
    required Color alternateSurface,
  }) {
    final Color softShadow = AppColors.primaryText.withValues(alpha: 0.14);
    final Color softOutline = AppColors.softBorder;

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: scaffoldBackground,
      colorScheme: ColorScheme.light(
        primary: AppColors.primaryText,
        onPrimary: AppColors.surface,
        secondary: AppColors.lime,
        onSecondary: AppColors.primaryText,
        secondaryContainer: AppColors.limeDark,
        onSecondaryContainer: AppColors.primaryText,
        surface: AppColors.surface,
        onSurface: AppColors.primaryText,
        onSurfaceVariant: AppColors.mutedText,
        outline: softOutline,
        shadow: softShadow,
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: alternateSurface,
        surfaceContainerLow: scaffoldBackground,
      ),
      textTheme: AppTypography.textTheme,
      iconTheme: const IconThemeData(
        color: AppColors.primaryText,
        size: AppDimensions.iconSize,
      ),
      appBarTheme: AppBarTheme(
        elevation: AppShadows.elevationNone,
        scrolledUnderElevation: AppShadows.elevationSoft,
        shadowColor: softShadow,
        surfaceTintColor: Colors.transparent,
        backgroundColor: scaffoldBackground,
        foregroundColor: AppColors.primaryText,
        centerTitle: true,
        titleTextStyle: AppTypography.screenTitle,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: AppShadows.elevationSoft,
        shadowColor: softShadow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.panel,
          side: BorderSide(
            color: softOutline,
            width: AppDimensions.borderWidth,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        elevation: AppShadows.elevationRaised,
        shadowColor: softShadow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.panel,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        elevation: AppShadows.elevationRaised,
        shadowColor: softShadow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.largeCardValue),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primaryText,
        disabledColor: alternateSurface,
        shadowColor: softShadow,
        selectedShadowColor: softShadow,
        surfaceTintColor: Colors.transparent,
        padding: AppSpacing.chipInsets,
        labelPadding: EdgeInsets.zero,
        labelStyle: AppTypography.buttonLabel,
        secondaryLabelStyle: AppTypography.buttonLabel.copyWith(
          color: AppColors.surface,
        ),
        side: BorderSide(
          color: softOutline,
          width: AppDimensions.borderWidth,
        ),
        shape: const StadiumBorder(),
        elevation: AppShadows.elevationSoft,
        pressElevation: AppShadows.elevationNone,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        hintStyle: AppTypography.bodyText.copyWith(color: AppColors.mutedText),
        labelStyle: AppTypography.bodyText.copyWith(color: AppColors.mutedText),
        border: OutlineInputBorder(
          borderRadius: AppRadius.panel,
          borderSide: BorderSide(
            color: softOutline,
            width: AppDimensions.borderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.panel,
          borderSide: BorderSide(
            color: AppColors.mutedText.withValues(alpha: 0.22),
            width: AppDimensions.borderWidth,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.panel,
          borderSide: BorderSide(
            color: AppColors.primaryText,
            width: AppDimensions.borderWidth,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryText,
          foregroundColor: AppColors.surface,
          elevation: AppShadows.elevationSoft,
          shadowColor: softShadow,
          surfaceTintColor: Colors.transparent,
          minimumSize: const Size(0, AppDimensions.primaryActionHeight),
          padding: AppSpacing.screenHorizontalInsets,
          shape: const StadiumBorder(),
          textStyle: AppTypography.buttonLabel.copyWith(
            color: AppColors.surface,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryText,
          foregroundColor: AppColors.surface,
          elevation: AppShadows.elevationSoft,
          shadowColor: softShadow,
          minimumSize: const Size(0, AppDimensions.primaryActionHeight),
          padding: AppSpacing.screenHorizontalInsets,
          shape: const StadiumBorder(),
          textStyle: AppTypography.buttonLabel.copyWith(
            color: AppColors.surface,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.primaryText,
          elevation: AppShadows.elevationSoft,
          shadowColor: softShadow,
          minimumSize: const Size(0, AppDimensions.primaryActionHeight),
          padding: AppSpacing.screenHorizontalInsets,
          side: BorderSide(
            color: softOutline,
            width: AppDimensions.borderWidth,
          ),
          shape: const StadiumBorder(),
          textStyle: AppTypography.buttonLabel,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.softBorder,
        thickness: AppDimensions.borderWidth,
        space: AppSpacing.s16,
      ),
    );
  }

  static ThemeData _buildDarkTheme() {
    final Color darkSurface = AppColors.primaryText.withValues(alpha: 0.92);
    final Color darkCard = Color.alphaBlend(
      AppColors.surface.withValues(alpha: 0.08),
      AppColors.primaryText,
    );
    final Color darkMuted = AppColors.surface.withValues(alpha: 0.68);
    final Color darkBorder = AppColors.surface.withValues(alpha: 0.14);
    final Color darkShadow = Colors.black.withValues(alpha: 0.45);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: AppTypography.fontFamily,
      scaffoldBackgroundColor: AppColors.primaryText,
      colorScheme: ColorScheme.dark(
        primary: AppColors.lime,
        onPrimary: AppColors.primaryText,
        secondary: AppColors.lime,
        onSecondary: AppColors.primaryText,
        secondaryContainer: AppColors.limeDark,
        onSecondaryContainer: AppColors.primaryText,
        surface: darkCard,
        onSurface: AppColors.surface,
        onSurfaceVariant: darkMuted,
        outline: darkBorder,
        shadow: darkShadow,
        surfaceTint: Colors.transparent,
        surfaceContainerLowest: AppColors.primaryText,
        surfaceContainerLow: darkSurface,
      ),
      textTheme: AppTypography.textTheme.apply(
        bodyColor: AppColors.surface,
        displayColor: AppColors.surface,
      ),
      iconTheme: const IconThemeData(
        color: AppColors.surface,
        size: AppDimensions.iconSize,
      ),
      appBarTheme: AppBarTheme(
        elevation: AppShadows.elevationNone,
        scrolledUnderElevation: AppShadows.elevationSoft,
        shadowColor: darkShadow,
        surfaceTintColor: Colors.transparent,
        backgroundColor: AppColors.primaryText,
        foregroundColor: AppColors.surface,
        centerTitle: true,
        titleTextStyle: AppTypography.screenTitle.copyWith(
          color: AppColors.surface,
        ),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: AppShadows.elevationSoft,
        shadowColor: darkShadow,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.panel,
          side: BorderSide(
            color: darkBorder,
            width: AppDimensions.borderWidth,
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: darkCard,
        elevation: AppShadows.elevationRaised,
        shadowColor: darkShadow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.panel,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: darkCard,
        elevation: AppShadows.elevationRaised,
        shadowColor: darkShadow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.largeCardValue),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: darkCard,
        selectedColor: AppColors.lime,
        disabledColor: darkSurface,
        shadowColor: darkShadow,
        selectedShadowColor: darkShadow,
        surfaceTintColor: Colors.transparent,
        padding: AppSpacing.chipInsets,
        labelPadding: EdgeInsets.zero,
        labelStyle: AppTypography.buttonLabel.copyWith(
          color: AppColors.surface,
        ),
        secondaryLabelStyle: AppTypography.buttonLabel.copyWith(
          color: AppColors.primaryText,
        ),
        side: BorderSide(color: darkBorder, width: AppDimensions.borderWidth),
        shape: const StadiumBorder(),
        elevation: AppShadows.elevationSoft,
        pressElevation: AppShadows.elevationNone,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        hintStyle: AppTypography.bodyText.copyWith(color: darkMuted),
        labelStyle: AppTypography.bodyText.copyWith(color: darkMuted),
        border: OutlineInputBorder(
          borderRadius: AppRadius.panel,
          borderSide: BorderSide(
            color: darkBorder,
            width: AppDimensions.borderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.panel,
          borderSide: BorderSide(
            color: darkBorder,
            width: AppDimensions.borderWidth,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.panel,
          borderSide: BorderSide(
            color: AppColors.lime,
            width: AppDimensions.borderWidth,
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.primaryText,
          elevation: AppShadows.elevationSoft,
          shadowColor: darkShadow,
          surfaceTintColor: Colors.transparent,
          minimumSize: const Size(0, AppDimensions.primaryActionHeight),
          padding: AppSpacing.screenHorizontalInsets,
          shape: const StadiumBorder(),
          textStyle: AppTypography.buttonLabel.copyWith(
            color: AppColors.primaryText,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.lime,
          foregroundColor: AppColors.primaryText,
          elevation: AppShadows.elevationSoft,
          shadowColor: darkShadow,
          minimumSize: const Size(0, AppDimensions.primaryActionHeight),
          padding: AppSpacing.screenHorizontalInsets,
          shape: const StadiumBorder(),
          textStyle: AppTypography.buttonLabel.copyWith(
            color: AppColors.primaryText,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: darkCard,
          foregroundColor: AppColors.surface,
          elevation: AppShadows.elevationSoft,
          shadowColor: darkShadow,
          minimumSize: const Size(0, AppDimensions.primaryActionHeight),
          padding: AppSpacing.screenHorizontalInsets,
          side: BorderSide(
            color: darkBorder,
            width: AppDimensions.borderWidth,
          ),
          shape: const StadiumBorder(),
          textStyle: AppTypography.buttonLabel.copyWith(
            color: AppColors.surface,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: darkBorder,
        thickness: AppDimensions.borderWidth,
        space: AppSpacing.s16,
      ),
    );
  }
}
