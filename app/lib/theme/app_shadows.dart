import 'package:flutter/widgets.dart';

/// Elevation and neumorphic shadow tokens for the AutoCare design system.
abstract final class AppShadows {
  /// Zero elevation for flat surfaces.
  static const double elevationNone = 0.0;

  /// Soft elevation for neumorphic cards, chips, and raised controls.
  static const double elevationSoft = 4.0;

  /// Raised elevation for prominent surfaces and bottom sheets.
  static const double elevationRaised = 6.0;

  /// Empty shadow list when no shadow should be drawn.
  static const List<BoxShadow> none = <BoxShadow>[];

  /// Dual-directional neumorphic shadow for light cards and panels.
  static const List<BoxShadow> neumorphicLight = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.92),
      offset: Offset(-6, -6),
      blurRadius: 14,
      spreadRadius: 1,
    ),
    BoxShadow(
      color: Color.fromRGBO(23, 17, 15, 0.15),
      offset: Offset(6, 6),
      blurRadius: 16,
      spreadRadius: 0,
    ),
  ];

  /// Subtle neumorphic shadow for light chips, buttons, and inputs.
  static const List<BoxShadow> neumorphicSoft = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.88),
      offset: Offset(-3, -3),
      blurRadius: 8,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color.fromRGBO(23, 17, 15, 0.13),
      offset: Offset(3, 3),
      blurRadius: 9,
      spreadRadius: 0,
    ),
  ];

  /// Subtle pressed shadow for active/selected light neumorphic controls.
  static const List<BoxShadow> neumorphicPressed = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(23, 17, 15, 0.18),
      offset: Offset(2, 2),
      blurRadius: 6,
      spreadRadius: -1,
    ),
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.72),
      offset: Offset(-2, -2),
      blurRadius: 6,
      spreadRadius: -1,
    ),
  ];

  /// Dual-directional neumorphic shadow for dark cards and panels.
  static const List<BoxShadow> neumorphicDark = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.08),
      offset: Offset(-5, -5),
      blurRadius: 12,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.55),
      offset: Offset(6, 6),
      blurRadius: 14,
      spreadRadius: 0,
    ),
  ];

  /// Subtle neumorphic shadow for dark chips, buttons, and inputs.
  static const List<BoxShadow> neumorphicSoftDark = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(255, 255, 255, 0.06),
      offset: Offset(-3, -3),
      blurRadius: 7,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 0.45),
      offset: Offset(3, 3),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  /// Returns the card/panel neumorphic shadow set for [brightness].
  static List<BoxShadow> forBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? neumorphicDark : neumorphicLight;
  }

  /// Returns the compact control neumorphic shadow set for [brightness].
  static List<BoxShadow> softForBrightness(Brightness brightness) {
    return brightness == Brightness.dark ? neumorphicSoftDark : neumorphicSoft;
  }
}
