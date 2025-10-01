import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/data/profile_auth_data_source.dart';
import 'package:gymviking/src/features/profile/data/profile_table_data_source.dart';
import 'package:gymviking/src/features/profile/data/supabase_profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileAuthDataSource extends Mock
    implements ProfileAuthDataSource {}

class _MockProfileTableDataSource extends Mock
    implements ProfileTableDataSource {}

void main() {
  late _MockProfileAuthDataSource authDataSource;
  late _MockProfileTableDataSource tableDataSource;
  late SupabaseProfileRepository repository;

  setUp(() {
    authDataSource = _MockProfileAuthDataSource();
    tableDataSource = _MockProfileTableDataSource();
    repository = SupabaseProfileRepository(authDataSource, tableDataSource);
  });

  group('getProfile', () {
    Future<void> setupAuth() async {
      when(authDataSource.currentUser).thenAnswer(
        (_) async =>
            const ProfileAuthInfo(id: 'user-id', email: 'user@example.com'),
      );
    }

    test('returns default profile when table row missing', () async {
      await setupAuth();
      when(
        () => tableDataSource.fetchProfileById('user-id'),
      ).thenAnswer((_) async => null);

      final result = await repository.getProfile();

      expect(
        result,
        equals(const ProfileUser(id: 'user-id', email: 'user@example.com')),
      );
    });

    test('returns profile with data when row exists', () async {
      await setupAuth();
      when(() => tableDataSource.fetchProfileById('user-id')).thenAnswer(
        (_) async => {
          'display_name': 'Viking',
          'avatar_url': 'https://example.com/avatar.png',
        },
      );

      final result = await repository.getProfile();

      expect(
        result,
        equals(
          const ProfileUser(
            id: 'user-id',
            email: 'user@example.com',
            displayName: 'Viking',
            avatarUrl: 'https://example.com/avatar.png',
          ),
        ),
      );
    });

    test('throws when no auth user available', () async {
      when(authDataSource.currentUser).thenAnswer((_) async => null);

      await expectLater(repository.getProfile, throwsA(isA<StateError>()));
    });
  });

  group('upsertProfile', () {
    test('persists payload and returns updated model', () async {
      when(authDataSource.currentUser).thenAnswer(
        (_) async =>
            const ProfileAuthInfo(id: 'user-id', email: 'user@example.com'),
      );
      when(
        () => tableDataSource.upsertProfile(any()),
      ).thenAnswer((_) async => {});

      final result = await repository.upsertProfile(displayName: 'Ragnar');

      expect(
        result,
        equals(
          const ProfileUser(
            id: 'user-id',
            email: 'user@example.com',
            displayName: 'Ragnar',
            avatarUrl: null,
          ),
        ),
      );
      verify(
        () => tableDataSource.upsertProfile(
          any(that: containsPair('display_name', 'Ragnar')),
        ),
      ).called(1);
    });

    test('throws when no auth user available', () async {
      when(authDataSource.currentUser).thenAnswer((_) async => null);

      await expectLater(
        () => repository.upsertProfile(displayName: 'Ragnar'),
        throwsA(isA<StateError>()),
      );
    });
  });
}
