import 'package:flutter/material.dart';

import 'package:app/app.dart';
import 'package:app/features/auth/services/auth_service.dart';
import 'package:app/features/settings/services/settings_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SettingsService settingsService = SettingsService();
  final AuthService authService = AuthService();
  await Future.wait<void>(<Future<void>>[
    settingsService.load(),
    authService.initialize(),
  ]);
  runApp(
    AutoCareApp(
      settingsService: settingsService,
      authService: authService,
    ),
  );
}
