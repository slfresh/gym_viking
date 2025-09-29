import 'package:gymviking/src/features/auth/domain/auth_user.dart';

/// Contract for authentication operations backed by Supabase.
abstract class AuthRepository {
  Future<void> signInWithEmail(String email);
  Future<void> signInWithGoogle();
  Future<void> signOut();

  Stream<AuthUser?> watchAuthState();
  Future<AuthUser?> getCurrentUser();
  Future<void> handleDeepLink(Uri uri);
}
