import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/data/profile_auth_data_source.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _MockGoTrueClient extends Mock implements supabase.GoTrueClient {}

class _MockSupabaseUser extends Mock implements supabase.User {}

void main() {
  group('SupabaseProfileAuthDataSource', () {
    test('returns null when no user is signed in', () async {
      final auth = _MockGoTrueClient();
      when(() => auth.currentUser).thenReturn(null);
      final dataSource = SupabaseProfileAuthDataSource(auth);

      final result = await dataSource.currentUser();

      expect(result, isNull);
    });

    test('maps signed-in user to ProfileAuthInfo', () async {
      final auth = _MockGoTrueClient();
      final supabaseUser = _MockSupabaseUser();
      when(() => supabaseUser.id).thenReturn('user-id');
      when(() => supabaseUser.email).thenReturn('user@example.com');
      when(() => auth.currentUser).thenReturn(supabaseUser);

      final dataSource = SupabaseProfileAuthDataSource(auth);

      final result = await dataSource.currentUser();

      expect(result, isNotNull);
      expect(result?.id, 'user-id');
      expect(result?.email, 'user@example.com');
    });
  });
}
