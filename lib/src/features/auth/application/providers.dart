import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/core/di/providers.dart';
import 'package:gymviking/src/features/auth/data/supabase_auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final redirectUrl = dotenv.env['SUPABASE_REDIRECT_URL'];
  return SupabaseAuthRepository(client, redirectUrl: redirectUrl);
});
