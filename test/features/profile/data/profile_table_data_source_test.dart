import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/data/profile_table_data_source.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _MockSupabaseClient extends Mock implements supabase.SupabaseClient {}

void main() {
  test('fetchProfileById returns data when provided by fetchFn', () async {
    const id = 'user-id';
    final client = _MockSupabaseClient();
    final fetchFn = MockFetchFn();
    final upsertFn = MockUpsertFn();

    when(
      () => fetchFn.call(id),
    ).thenAnswer((_) async => {'id': id, 'display_name': 'Viking'});

    final dataSource = SupabaseProfileTableDataSource(
      client,
      fetchFn: fetchFn.call,
      upsertFn: upsertFn.call,
    );

    final result = await dataSource.fetchProfileById(id);

    expect(result, equals({'id': id, 'display_name': 'Viking'}));
    verify(() => fetchFn.call(id)).called(1);
    verifyNever(() => upsertFn.call(any()));
  });

  test('fetchProfileById returns null when fetchFn yields null', () async {
    const id = 'missing';
    final client = _MockSupabaseClient();
    final fetchFn = MockFetchFn();
    final upsertFn = MockUpsertFn();

    when(() => fetchFn.call(id)).thenAnswer((_) async => null);

    final dataSource = SupabaseProfileTableDataSource(
      client,
      fetchFn: fetchFn.call,
      upsertFn: upsertFn.call,
    );

    final result = await dataSource.fetchProfileById(id);

    expect(result, isNull);
    verify(() => fetchFn.call(id)).called(1);
    verifyNever(() => upsertFn.call(any()));
  });

  test('upsertProfile delegates payload via upsertFn', () async {
    const payload = {'id': 'user-id', 'display_name': 'Ragnar'};
    final client = _MockSupabaseClient();
    final fetchFn = MockFetchFn();
    final upsertFn = MockUpsertFn();

    when(() => upsertFn.call(payload)).thenAnswer((_) async {});

    final dataSource = SupabaseProfileTableDataSource(
      client,
      fetchFn: fetchFn.call,
      upsertFn: upsertFn.call,
    );

    await dataSource.upsertProfile(payload);

    verify(() => upsertFn.call(payload)).called(1);
    verifyNever(() => fetchFn.call(any()));
  });
}

class MockFetchFn extends Mock {
  Future<Map<String, dynamic>?> call(String id);
}

class MockUpsertFn extends Mock {
  Future<void> call(Map<String, dynamic> payload);
}
