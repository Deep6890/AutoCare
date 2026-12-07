import 'package:flutter/widgets.dart';

/// Navigation item metadata consumed by `AppBottomNavBar`.
class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}
