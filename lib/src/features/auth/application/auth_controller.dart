import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/features/auth/application/providers.dart';
import 'package:gymviking/src/features/auth/domain/auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_user.dart';

final authControllerProvider =
    AutoDisposeAsyncNotifierProvider<AuthController, AuthUser?>(
      AuthController.new,
    );

class AuthController extends AutoDisposeAsyncNotifier<AuthUser?> {
  StreamSubscription<AuthUser?>? _authSubscription;
  StreamSubscription<Uri?>? _linkSubscription;

  @override
  Future<AuthUser?> build() async {
    final repository = ref.watch(authRepositoryProvider);
    final appLinks = ref.watch(appLinksProvider);
    final current = await repository.getCurrentUser();

    _authSubscription?.cancel();
    _authSubscription = repository.watchAuthState().listen((user) {
      state = AsyncData(user);
    });
    ref.onDispose(() => _authSubscription?.cancel());

    _linkSubscription?.cancel();
    final initialUri = await appLinks.getInitialAppLink();
    if (initialUri != null) {
      await repository.handleDeepLink(initialUri);
    }

    _linkSubscription = appLinks.uriLinkStream.listen(
      (uri) async {
        await repository.handleDeepLink(uri);
      },
      onError: (Object error, StackTrace stackTrace) {
        state = AsyncError(error, stackTrace);
      },
    );
    ref.onDispose(() => _linkSubscription?.cancel());

    return current;
  }

  Future<bool> sendMagicLink(String email) async {
    final repository = ref.read(authRepositoryProvider);
    final previous = state;
    state = const AsyncLoading();

    try {
      await repository.signInWithEmail(email);
      state = previous;
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<bool> signOut() async {
    final repository = ref.read(authRepositoryProvider);
    final previous = state;
    state = const AsyncLoading();

    try {
      await repository.signOut();
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      state = previous;
      return false;
    }
  }

  Future<bool> signInWithGoogle() async {
    final repository = ref.read(authRepositoryProvider);
    state = const AsyncLoading();

    try {
      await repository.signInWithGoogle();
      state = const AsyncData(null);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
