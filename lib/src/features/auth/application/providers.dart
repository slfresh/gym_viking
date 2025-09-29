import 'package:app_links/app_links.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/features/auth/data/supabase_auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

final supabaseClientProvider = Provider<supabase.SupabaseClient>((ref) {
  return supabase.Supabase.instance.client;
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final client = ref.watch(supabaseClientProvider);
  final redirectUrl = dotenv.env['SUPABASE_REDIRECT_URL'];
  return SupabaseAuthRepository(client, redirectUrl: redirectUrl);
});

final appLinksProvider = Provider<AppLinks>((ref) {
  return AppLinks();
});
