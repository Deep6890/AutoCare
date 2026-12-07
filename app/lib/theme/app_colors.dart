import 'package:flutter/material.dart';

/// Application color palette tokens defined in `app/degine.md`.
abstract final class AppColors {
  /// Main screen background (`#E7F0C8`).
  static const Color background = Color(0xFFE7F0C8);

  /// Alternate light surface (`#F1F2D4`).
  static const Color backgroundLight = Color(0xFFF1F2D4);

  /// Accent surfaces (`#C7D65A`).
  static const Color lime = Color(0xFFC7D65A);

  /// Selected cards and highlights (`#B6C832`).
  static const Color limeDark = Color(0xFFB6C832);

  /// Highlighted accent text (`#789600`).
  static const Color accentText = Color(0xFF789600);

  /// Headings, body text, and dark selected controls (`#17110F`).
  static const Color primaryText = Color(0xFF17110F);

  /// Cards, panels, and light controls (`#FFFFFF`).
  static const Color surface = Color(0xFFFFFFFF);

  /// Supporting / secondary text (`rgba(23, 17, 15, 0.62)`).
  static const Color mutedText = Color.fromRGBO(23, 17, 15, 0.62);

  /// Subtle outlines and translucent light surfaces (`rgba(255, 255, 255, 0.78)`).
  static const Color softBorder = Color.fromRGBO(255, 255, 255, 0.78);
}
