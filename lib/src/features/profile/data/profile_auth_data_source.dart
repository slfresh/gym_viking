import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class ProfileAuthInfo {
  const ProfileAuthInfo({required this.id, required this.email});

  final String id;
  final String email;
}

abstract class ProfileAuthDataSource {
  Future<ProfileAuthInfo?> currentUser();
}

class SupabaseProfileAuthDataSource implements ProfileAuthDataSource {
  SupabaseProfileAuthDataSource(this._auth);

  final supabase.GoTrueClient _auth;

  @override
  Future<ProfileAuthInfo?> currentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return ProfileAuthInfo(id: user.id, email: user.email ?? '');
  }
}
