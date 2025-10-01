import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/auth/application/auth_controller.dart';
import 'package:gymviking/src/features/auth/application/providers.dart';
import 'package:gymviking/src/core/di/providers.dart';
import 'package:gymviking/src/features/auth/domain/auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_user.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockAppLinks extends Mock implements AppLinks {}

const _sampleUser = AuthUser(id: 'user-id', email: 'user@example.com');

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('redirect://callback'));
  });

  ProviderContainer createContainer({
    required _MockAuthRepository repository,
    required _MockAppLinks appLinks,
  }) {
    return ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        appLinksProvider.overrideWithValue(appLinks),
      ],
    );
  }

  test(
    'build returns current user and updates with auth state changes',
    () async {
      final repository = _MockAuthRepository();
      final appLinks = _MockAppLinks();
      final authChanges = StreamController<AuthUser?>();
      final linkChanges = StreamController<Uri>();

      when(repository.getCurrentUser).thenAnswer((_) async => _sampleUser);
      when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
      when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
      when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
      when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

      final container = createContainer(
        repository: repository,
        appLinks: appLinks,
      );
      final states = <AsyncValue<AuthUser?>>[];
      final listener = container.listen<AsyncValue<AuthUser?>>(
        authControllerProvider,
        (previous, next) => states.add(next),
        fireImmediately: true,
      );

      addTearDown(() async {
        await authChanges.close();
        await linkChanges.close();
        listener.close();
        container.dispose();
      });

      final result = await container.read(authControllerProvider.future);
      expect(result, equals(_sampleUser));

      expect(
        states.whereType<AsyncLoading<AuthUser?>>().length,
        greaterThanOrEqualTo(1),
      );
      expect(states.last, equals(const AsyncData<AuthUser?>(_sampleUser)));

      await pumpEventQueue();
      authChanges.add(null);
      await pumpEventQueue(times: 2);

      expect(states.last, equals(const AsyncData<AuthUser?>(null)));
    },
  );

  test(
    'sendMagicLink returns true on success and restores previous state',
    () async {
      final repository = _MockAuthRepository();
      final appLinks = _MockAppLinks();
      final authChanges = StreamController<AuthUser?>();
      final linkChanges = StreamController<Uri>();

      when(repository.getCurrentUser).thenAnswer((_) async => null);
      when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
      when(() => repository.signInWithEmail(any())).thenAnswer((_) async {});
      when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
      when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
      when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

      final container = createContainer(
        repository: repository,
        appLinks: appLinks,
      );

      addTearDown(() async {
        await authChanges.close();
        await linkChanges.close();
        container.dispose();
      });

      await container.read(authControllerProvider.future);
      final notifier = container.read(authControllerProvider.notifier);

      final result = await notifier.sendMagicLink('user@example.com');

      expect(result, isTrue);
      verify(() => repository.signInWithEmail('user@example.com')).called(1);
      expect(container.read(authControllerProvider).isLoading, isFalse);
    },
  );

  test('sendMagicLink returns false on failure and sets error state', () async {
    final repository = _MockAuthRepository();
    final appLinks = _MockAppLinks();
    final authChanges = StreamController<AuthUser?>();
    final linkChanges = StreamController<Uri>();

    when(repository.getCurrentUser).thenAnswer((_) async => null);
    when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
    when(
      () => repository.signInWithEmail(any()),
    ).thenThrow(Exception('network failure'));
    when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
    when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
    when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

    final container = createContainer(
      repository: repository,
      appLinks: appLinks,
    );

    addTearDown(() async {
      await authChanges.close();
      await linkChanges.close();
      container.dispose();
    });

    await container.read(authControllerProvider.future);
    final notifier = container.read(authControllerProvider.notifier);

    final result = await notifier.sendMagicLink('user@example.com');

    expect(result, isFalse);
    expect(container.read(authControllerProvider).hasError, isTrue);
  });

  test('signOut clears state when successful', () async {
    final repository = _MockAuthRepository();
    final appLinks = _MockAppLinks();
    final authChanges = StreamController<AuthUser?>();
    final linkChanges = StreamController<Uri>();

    when(repository.getCurrentUser).thenAnswer((_) async => _sampleUser);
    when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
    when(repository.signOut).thenAnswer((_) async {});
    when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
    when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
    when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

    final container = createContainer(
      repository: repository,
      appLinks: appLinks,
    );

    addTearDown(() async {
      await authChanges.close();
      await linkChanges.close();
      container.dispose();
    });

    await container.read(authControllerProvider.future);
    final notifier = container.read(authControllerProvider.notifier);

    final result = await notifier.signOut();

    expect(result, isTrue);
    expect(
      container.read(authControllerProvider),
      const AsyncData<AuthUser?>(null),
    );
    verify(repository.signOut).called(1);
  });

  test(
    'signOut returns false on failure and restores previous state',
    () async {
      final repository = _MockAuthRepository();
      final appLinks = _MockAppLinks();
      final authChanges = StreamController<AuthUser?>();
      final linkChanges = StreamController<Uri>();

      when(repository.getCurrentUser).thenAnswer((_) async => _sampleUser);
      when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
      when(repository.signOut).thenThrow(Exception('sign out failed'));
      when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
      when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
      when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

      final container = createContainer(
        repository: repository,
        appLinks: appLinks,
      );

      addTearDown(() async {
        await authChanges.close();
        await linkChanges.close();
        container.dispose();
      });

      await container.read(authControllerProvider.future);
      final notifier = container.read(authControllerProvider.notifier);

      final result = await notifier.signOut();

      expect(result, isFalse);
      final state = container.read(authControllerProvider);
      expect(state is AsyncData<AuthUser?>, isTrue);
      expect(state.value, equals(_sampleUser));
    },
  );

  test('handleDeepLink is invoked for initial and incoming URIs', () async {
    final repository = _MockAuthRepository();
    final appLinks = _MockAppLinks();
    final authChanges = StreamController<AuthUser?>();
    final linkChanges = StreamController<Uri>();
    final initialUri = Uri.parse('scheme://initial');
    final incomingUri = Uri.parse('scheme://incoming');

    when(repository.getCurrentUser).thenAnswer((_) async => null);
    when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
    when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
    when(appLinks.getInitialAppLink).thenAnswer((_) async => initialUri);
    when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

    final container = createContainer(
      repository: repository,
      appLinks: appLinks,
    );

    addTearDown(() async {
      await authChanges.close();
      await linkChanges.close();
      container.dispose();
    });

    await container.read(authControllerProvider.future);

    verify(() => repository.handleDeepLink(initialUri)).called(1);

    linkChanges.add(incomingUri);
    await pumpEventQueue();

    verify(() => repository.handleDeepLink(incomingUri)).called(1);
  });

  test('signInWithGoogle returns true on success', () async {
    final repository = _MockAuthRepository();
    final appLinks = _MockAppLinks();
    final authChanges = StreamController<AuthUser?>();
    final linkChanges = StreamController<Uri>();

    when(repository.getCurrentUser).thenAnswer((_) async => null);
    when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
    when(repository.signInWithGoogle).thenAnswer((_) async {});
    when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
    when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
    when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

    final container = createContainer(
      repository: repository,
      appLinks: appLinks,
    );

    addTearDown(() async {
      await authChanges.close();
      await linkChanges.close();
      container.dispose();
    });

    await container.read(authControllerProvider.future);
    final notifier = container.read(authControllerProvider.notifier);

    final result = await notifier.signInWithGoogle();

    expect(result, isTrue);
    verify(repository.signInWithGoogle).called(1);
    expect(
      container.read(authControllerProvider),
      const AsyncData<AuthUser?>(null),
    );
  });

  test(
    'signInWithGoogle returns false on failure and sets error state',
    () async {
      final repository = _MockAuthRepository();
      final appLinks = _MockAppLinks();
      final authChanges = StreamController<AuthUser?>();
      final linkChanges = StreamController<Uri>();

      when(repository.getCurrentUser).thenAnswer((_) async => null);
      when(repository.watchAuthState).thenAnswer((_) => authChanges.stream);
      when(repository.signInWithGoogle).thenThrow(Exception('oauth failed'));
      when(() => repository.handleDeepLink(any())).thenAnswer((_) async {});
      when(appLinks.getInitialAppLink).thenAnswer((_) async => null);
      when(() => appLinks.uriLinkStream).thenAnswer((_) => linkChanges.stream);

      final container = createContainer(
        repository: repository,
        appLinks: appLinks,
      );

      addTearDown(() async {
        await authChanges.close();
        await linkChanges.close();
        container.dispose();
      });

      await container.read(authControllerProvider.future);
      final notifier = container.read(authControllerProvider.notifier);

      final result = await notifier.signInWithGoogle();

      expect(result, isFalse);
      expect(container.read(authControllerProvider).hasError, isTrue);
    },
  );
}
