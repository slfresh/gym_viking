import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

typedef ProfileFetchFn = Future<Map<String, dynamic>?> Function(String id);
typedef ProfileUpsertFn = Future<void> Function(Map<String, dynamic> payload);

abstract class ProfileTableDataSource {
  Future<Map<String, dynamic>?> fetchProfileById(String id);
  Future<void> upsertProfile(Map<String, dynamic> payload);
}

class SupabaseProfileTableDataSource implements ProfileTableDataSource {
  SupabaseProfileTableDataSource(
    supabase.SupabaseClient client, {
    ProfileFetchFn? fetchFn,
    ProfileUpsertFn? upsertFn,
  }) : _fetchFn =
           fetchFn ??
           ((id) => client.from(_table).select().eq('id', id).maybeSingle()),
       _upsertFn =
           upsertFn ?? ((payload) => client.from(_table).upsert(payload));

  final ProfileFetchFn _fetchFn;
  final ProfileUpsertFn _upsertFn;
  static const _table = 'profiles';

  @override
  Future<Map<String, dynamic>?> fetchProfileById(String id) {
    return _fetchFn(id);
  }

  @override
  Future<void> upsertProfile(Map<String, dynamic> payload) {
    return _upsertFn(payload);
  }
}
