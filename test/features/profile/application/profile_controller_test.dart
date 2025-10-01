import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/profile/application/providers.dart';
import 'package:gymviking/src/features/profile/application/repository_providers.dart';
import 'package:gymviking/src/features/profile/domain/profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';

class _FakeRepository implements ProfileRepository {
  _FakeRepository({required this.onGetProfile, required this.onUpsertProfile});

  final Future<ProfileUser> Function() onGetProfile;
  final Future<ProfileUser> Function({String? displayName, String? avatarUrl})
  onUpsertProfile;

  @override
  Future<ProfileUser> getProfile() => onGetProfile();

  @override
  Future<ProfileUser> upsertProfile({String? displayName, String? avatarUrl}) =>
      onUpsertProfile(displayName: displayName, avatarUrl: avatarUrl);
}

void main() {
  ProviderContainer createContainer(ProfileRepository repository) {
    return ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
  }

  test('build loads profile on initialization', () async {
    const profile = ProfileUser(id: 'id', email: 'user@example.com');
    final repository = _FakeRepository(
      onGetProfile: () async => profile,
      onUpsertProfile: ({displayName, avatarUrl}) async => profile,
    );

    final container = createContainer(repository);
    addTearDown(container.dispose);

    final state = await container.read(profileControllerProvider.future);

    expect(state.profile, equals(profile));
  });

  test('refreshProfile updates state with new profile', () async {
    const initial = ProfileUser(id: '1', email: 'first@example.com');
    const updated = ProfileUser(id: '1', email: 'second@example.com');
    var current = initial;

    final repository = _FakeRepository(
      onGetProfile: () async => current,
      onUpsertProfile: ({displayName, avatarUrl}) async => current,
    );

    final container = createContainer(repository);
    addTearDown(container.dispose);

    await container.read(profileControllerProvider.future);

    current = updated;
    await container.read(profileControllerProvider.notifier).refreshProfile();

    final state = container.read(profileControllerProvider);
    expect(state.value?.profile, equals(updated));
  });

  test('saveProfile updates profile and returns true on success', () async {
    const initial = ProfileUser(
      id: '1',
      email: 'user@example.com',
      displayName: 'Old',
    );
    const updated = ProfileUser(
      id: '1',
      email: 'user@example.com',
      displayName: 'New',
    );
    var current = initial;

    final repository = _FakeRepository(
      onGetProfile: () async => current,
      onUpsertProfile: ({displayName, avatarUrl}) async {
        current = updated;
        return updated;
      },
    );

    final container = createContainer(repository);
    addTearDown(container.dispose);

    await container.read(profileControllerProvider.future);

    final result = await container
        .read(profileControllerProvider.notifier)
        .saveProfile(displayName: 'New');

    expect(result, isTrue);
    final state = container.read(profileControllerProvider);
    expect(state.value?.profile, equals(updated));
  });

  test(
    'saveProfile returns false on failure and keeps previous state',
    () async {
      const profile = ProfileUser(
        id: '1',
        email: 'user@example.com',
        displayName: 'Old',
      );

      final repository = _FakeRepository(
        onGetProfile: () async => profile,
        onUpsertProfile: ({displayName, avatarUrl}) async {
          throw Exception('network error');
        },
      );

      final container = createContainer(repository);
      addTearDown(container.dispose);

      await container.read(profileControllerProvider.future);

      final result = await container
          .read(profileControllerProvider.notifier)
          .saveProfile(displayName: 'New');

      expect(result, isFalse);
      final state = container.read(profileControllerProvider);
      expect(state.value?.profile, equals(profile));
      expect(state.value?.error, isA<Exception>());
    },
  );
}
