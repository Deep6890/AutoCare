import 'package:flutter/widgets.dart';

/// Border radius tokens defined in `app/degine.md`.
abstract final class AppRadius {
  /// Large card corner radius (28–32 px).
  static const double largeCardValue = 32.0;

  /// Information panel corner radius (24–28 px).
  static const double panelValue = 24.0;

  /// Fully rounded pill radius for buttons, chips, and capsules.
  static const double pillValue = 999.0;

  /// [BorderRadius] for large feature cards.
  static const BorderRadius largeCard = BorderRadius.all(
    Radius.circular(largeCardValue),
  );

  /// [BorderRadius] for white information panels.
  static const BorderRadius panel = BorderRadius.all(
    Radius.circular(panelValue),
  );

  /// Fully rounded [BorderRadius] for buttons, chips, and bottom capsules.
  static const BorderRadius pill = BorderRadius.all(
    Radius.circular(pillValue),
  );
}
