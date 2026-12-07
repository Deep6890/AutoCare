import 'package:flutter/widgets.dart';

/// 4 px spacing scale and semantic spacing tokens defined in `app/degine.md`.
abstract final class AppSpacing {
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s20 = 20.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;

  /// Screen side padding (18–20 px).
  static const double screenHorizontal = s20;

  /// Vertical spacing between major sections (20–24 px).
  static const double sectionGap = s24;

  /// Gap between small controls (8–12 px).
  static const double controlGap = s12;

  /// Internal padding for white information panels (18–22 px).
  static const double panelPadding = s20;

  /// Horizontal padding inside category chips (18–22 px).
  static const double chipHorizontalPadding = s20;

  /// Standard horizontal screen padding insets.
  static const EdgeInsets screenHorizontalInsets = EdgeInsets.symmetric(
    horizontal: screenHorizontal,
  );

  /// Standard internal padding insets for information panels.
  static const EdgeInsets panelInsets = EdgeInsets.all(panelPadding);

  /// Standard horizontal padding insets for category chips.
  static const EdgeInsets chipInsets = EdgeInsets.symmetric(
    horizontal: chipHorizontalPadding,
  );
}
