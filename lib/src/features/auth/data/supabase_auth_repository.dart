import 'package:gymviking/src/features/auth/domain/auth_repository.dart';
import 'package:gymviking/src/features/auth/domain/auth_user.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, {this.redirectUrl});

  final supabase.SupabaseClient _client;
  final String? redirectUrl;

  @override
  Future<AuthUser?> getCurrentUser() async {
    final user = _client.auth.currentUser;
    return user == null ? null : AuthUser(id: user.id, email: user.email);
  }

  @override
  Future<void> signInWithEmail(String email) async {
    await _client.auth.signInWithOtp(
      email: email,
      emailRedirectTo: redirectUrl,
    );
  }

  @override
  Future<void> signInWithGoogle() async {
    await _client.auth.signInWithOAuth(
      supabase.OAuthProvider.google,
      redirectTo: redirectUrl,
    );
  }

  @override
  Future<void> signOut() => _client.auth.signOut();

  @override
  Stream<AuthUser?> watchAuthState() {
    return _client.auth.onAuthStateChange.map((event) {
      final user = event.session?.user;
      return user == null ? null : AuthUser(id: user.id, email: user.email);
    });
  }

  @override
  Future<void> handleDeepLink(Uri uri) async {
    await _client.auth.getSessionFromUrl(uri);
  }
}
