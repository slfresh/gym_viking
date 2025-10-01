import 'package:flutter/material.dart';

import 'auth_gate.dart';
import 'package:gymviking/src/core/theme/app_theme.dart';

/// Root application widget for GymViking.
class GymVikingApp extends StatelessWidget {
  const GymVikingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymViking',
      theme: AppTheme.light(),
      home: const AuthGate(),
    );
  }
}
