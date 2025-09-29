import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/core/bootstrap/bootstrap.dart';
import 'src/features/app/presentation/gym_viking_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await bootstrap();
  } catch (error, stackTrace) {
    debugPrint('Bootstrap failed: $error');
    debugPrintStack(stackTrace: stackTrace);
    return;
  }

  runApp(const ProviderScope(child: GymVikingApp()));
}
