import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/auth/data/supabase_auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_user.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _MockSupabaseClient extends Mock implements supabase.SupabaseClient {}

class _MockSupabaseAuth extends Mock implements supabase.GoTrueClient {}

class _MockSession extends Mock implements supabase.Session {}

class _MockUser extends Mock implements supabase.User {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('redirect://callback'));
  });

  late _MockSupabaseClient client;
  late _MockSupabaseAuth auth;
  late SupabaseAuthRepository repository;

  setUp(() {
    client = _MockSupabaseClient();
    auth = _MockSupabaseAuth();
    when(() => client.auth).thenReturn(auth);
    repository = SupabaseAuthRepository(
      client,
      redirectUrl: 'redirect://callback',
    );
  });

  group('getCurrentUser', () {
    test('returns null when no user is present', () async {
      when(() => auth.currentUser).thenReturn(null);

      final result = await repository.getCurrentUser();

      expect(result, isNull);
    });

    test('maps supabase user to AuthUser', () async {
      final supabaseUser = _MockUser();
      when(() => supabaseUser.id).thenReturn('user-id');
      when(() => supabaseUser.email).thenReturn('user@example.com');
      when(() => auth.currentUser).thenReturn(supabaseUser);

      final result = await repository.getCurrentUser();

      expect(result, const AuthUser(id: 'user-id', email: 'user@example.com'));
    });
  });

  group('signInWithEmail', () {
    test('delegates to signInWithOtp with redirect URL', () async {
      when(
        () => auth.signInWithOtp(
          email: any(named: 'email'),
          emailRedirectTo: any(named: 'emailRedirectTo'),
        ),
      ).thenAnswer((_) async {});

      await repository.signInWithEmail('user@example.com');

      verify(
        () => auth.signInWithOtp(
          email: 'user@example.com',
          emailRedirectTo: 'redirect://callback',
        ),
      ).called(1);
    });
  });

  group('signOut', () {
    test('delegates to signOut', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});

      await repository.signOut();

      verify(() => auth.signOut()).called(1);
    });
  });

  group('watchAuthState', () {
    test('maps auth state changes to AuthUser stream', () async {
      final controller = StreamController<supabase.AuthState>();
      when(() => auth.onAuthStateChange).thenAnswer((_) => controller.stream);

      final supabaseUser = _MockUser();
      final session = _MockSession();
      when(() => session.user).thenReturn(supabaseUser);
      when(() => supabaseUser.id).thenReturn('id');
      when(() => supabaseUser.email).thenReturn('email@example.com');

      final stream = repository.watchAuthState();
      controller.add(
        supabase.AuthState(supabase.AuthChangeEvent.signedIn, session),
      );

      await expectLater(
        stream,
        emits(const AuthUser(id: 'id', email: 'email@example.com')),
      );
      await controller.close();
    });

    test('emits null when session user is null', () async {
      final controller = StreamController<supabase.AuthState>();
      when(() => auth.onAuthStateChange).thenAnswer((_) => controller.stream);

      final stream = repository.watchAuthState();
      controller.add(
        supabase.AuthState(supabase.AuthChangeEvent.signedOut, null),
      );

      await expectLater(stream, emits(null));
      await controller.close();
    });
  });

  group('handleDeepLink', () {
    test('delegates to getSessionFromUrl', () async {
      when(() => auth.getSessionFromUrl(any())).thenAnswer(
        (_) async => supabase.AuthSessionUrlResponse(
          session: _MockSession(),
          redirectType: 'magiclink',
        ),
      );

      await repository.handleDeepLink(Uri.parse('redirect://callback'));

      verify(
        () => auth.getSessionFromUrl(Uri.parse('redirect://callback')),
      ).called(1);
    });
  });
}
