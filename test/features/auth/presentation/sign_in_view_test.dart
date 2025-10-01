import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/auth/application/auth_controller.dart';
import 'package:gymviking/src/features/auth/application/providers.dart';
import 'package:gymviking/src/core/di/providers.dart';
import 'package:gymviking/src/features/auth/domain/auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_user.dart';
import 'package:gymviking/src/features/auth/presentation/sign_in_view.dart';

class _FakeAuthRepository implements AuthRepository {
  bool signInCalled = false;

  @override
  Future<AuthUser?> getCurrentUser() async => null;

  @override
  Future<void> signInWithEmail(String email) async {
    signInCalled = true;
  }

  @override
  Future<void> signInWithGoogle() async {
    signInCalled = true;
  }

  @override
  Future<void> signOut() async {}

  @override
  Stream<AuthUser?> watchAuthState() => const Stream.empty();

  @override
  Future<void> handleDeepLink(Uri uri) async {}
}

class _FakeAppLinks extends Fake implements AppLinks {
  @override
  Future<Uri?> getInitialAppLink() async => null;

  @override
  Stream<Uri> get uriLinkStream => const Stream<Uri>.empty();
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this.repository);

  final _FakeAuthRepository repository;

  @override
  Future<AuthUser?> build() async {
    state = const AsyncData<AuthUser?>(null);
    return null;
  }

  @override
  Future<bool> sendMagicLink(String email) async {
    await repository.signInWithEmail(email);
    state = const AsyncData<AuthUser?>(null);
    return true;
  }

  @override
  Future<bool> signInWithGoogle() async {
    await repository.signInWithGoogle();
    state = const AsyncData<AuthUser?>(null);
    return true;
  }

  @override
  Future<bool> signOut() async {
    return true;
  }
}

void main() {
  testWidgets('renders sign-in form and sends magic link', (tester) async {
    final fakeRepository = _FakeAuthRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeRepository),
          appLinksProvider.overrideWithValue(_FakeAppLinks()),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(fakeRepository),
          ),
        ],
        child: const MaterialApp(home: SignInView()),
      ),
    );
    await tester.pump();

    expect(find.text('Welcome to GymViking'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'user@example.com');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(fakeRepository.signInCalled, isTrue);
  });
}
