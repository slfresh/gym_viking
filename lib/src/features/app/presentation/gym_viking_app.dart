import 'package:flutter/material.dart';

import 'auth_gate.dart';

/// Root application widget for GymViking.
class GymVikingApp extends StatelessWidget {
  const GymVikingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymViking',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}
