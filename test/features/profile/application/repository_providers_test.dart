import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/core/di/providers.dart';
import 'package:gymviking/src/features/profile/application/repository_providers.dart';
import 'package:gymviking/src/features/profile/data/profile_auth_data_source.dart';
import 'package:gymviking/src/features/profile/data/profile_table_data_source.dart';
import 'package:gymviking/src/features/profile/data/supabase_profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _MockSupabaseClient extends Mock implements supabase.SupabaseClient {}

class _MockProfileAuthDataSource extends Mock
    implements ProfileAuthDataSource {}

class _MockProfileTableDataSource extends Mock
    implements ProfileTableDataSource {}

void main() {
  test(
    'profileTableDataSourceProvider returns SupabaseProfileTableDataSource',
    () {
      final client = _MockSupabaseClient();
      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
      );
      addTearDown(container.dispose);

      final dataSource = container.read(profileTableDataSourceProvider);

      expect(dataSource, isA<SupabaseProfileTableDataSource>());
    },
  );

  test('profileRepositoryProvider composes auth and table data sources', () {
    final authDataSource = _MockProfileAuthDataSource();
    final tableDataSource = _MockProfileTableDataSource();
    final container = ProviderContainer(
      overrides: [
        profileAuthDataSourceProvider.overrideWithValue(authDataSource),
        profileTableDataSourceProvider.overrideWithValue(tableDataSource),
      ],
    );
    addTearDown(container.dispose);

    final repository = container.read(profileRepositoryProvider);

    expect(repository, isA<SupabaseProfileRepository>());
    expect(repository, isA<ProfileRepository>());
  });
}
