import 'package:app_links/app_links.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymviking/src/features/auth/application/providers.dart';
import 'package:gymviking/src/core/di/providers.dart';
import 'package:gymviking/src/features/auth/data/supabase_auth_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class _MockSupabaseClient extends Mock implements supabase.SupabaseClient {}

class _MockSupabaseAuth extends Mock implements supabase.GoTrueClient {}

void main() {
  setUpAll(() {
    registerFallbackValue(Uri.parse('redirect://callback'));
  });

  tearDown(() => dotenv.clean());

  test(
    'authRepositoryProvider composes SupabaseAuthRepository with redirect URL',
    () async {
      dotenv.testLoad(fileInput: 'SUPABASE_REDIRECT_URL=scheme://callback');

      final mockClient = _MockSupabaseClient();
      final mockAuth = _MockSupabaseAuth();

      when(() => mockClient.auth).thenReturn(mockAuth);
      when(mockAuth.signOut).thenAnswer((_) async {});

      final container = ProviderContainer(
        overrides: [supabaseClientProvider.overrideWithValue(mockClient)],
      );

      addTearDown(container.dispose);

      final repository = container.read(authRepositoryProvider);
      expect(repository, isA<SupabaseAuthRepository>());

      final supabaseRepository = repository as SupabaseAuthRepository;
      expect(supabaseRepository.redirectUrl, equals('scheme://callback'));

      await supabaseRepository.signOut();
      verify(mockAuth.signOut).called(1);

      // Reset env to avoid leaking into other tests
      dotenv.clean();
    },
  );

  test('appLinksProvider returns cached AppLinks instance', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final first = container.read(appLinksProvider);
    final second = container.read(appLinksProvider);

    expect(first, isA<AppLinks>());
    expect(identical(first, second), isTrue);
  });
}
