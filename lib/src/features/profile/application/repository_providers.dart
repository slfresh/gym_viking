import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/core/di/providers.dart';
import 'package:gymviking/src/features/profile/data/profile_auth_data_source.dart';
import 'package:gymviking/src/features/profile/data/profile_table_data_source.dart';
import 'package:gymviking/src/features/profile/data/supabase_profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_repository.dart';

final profileAuthDataSourceProvider = Provider<ProfileAuthDataSource>((ref) {
  final auth = ref.watch(supabaseClientProvider).auth;
  return SupabaseProfileAuthDataSource(auth);
});

final profileTableDataSourceProvider = Provider<ProfileTableDataSource>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return SupabaseProfileTableDataSource(client);
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  final auth = ref.watch(profileAuthDataSourceProvider);
  final table = ref.watch(profileTableDataSourceProvider);
  return SupabaseProfileRepository(auth, table);
});
