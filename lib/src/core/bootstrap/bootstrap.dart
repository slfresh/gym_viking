import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Loads environment configuration and initializes shared services.
///
/// Throws a [BootstrapException] when required environment variables are
/// missing or empty. The exception surfaces during application startup to
/// prevent the app from running with an invalid configuration.
Future<void> bootstrap() async {
  await dotenv.load();

  final supabaseUrl = dotenv.env['SUPABASE_URL'];
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'];

  if (supabaseUrl == null || supabaseUrl.isEmpty) {
    throw const BootstrapException('Missing SUPABASE_URL in .env');
  }

  if (supabaseAnonKey == null || supabaseAnonKey.isEmpty) {
    throw const BootstrapException('Missing SUPABASE_ANON_KEY in .env');
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
}

class BootstrapException implements Exception {
  const BootstrapException(this.message);

  final String message;

  @override
  String toString() => 'BootstrapException: $message';
}

