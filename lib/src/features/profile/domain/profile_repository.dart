import 'profile_user.dart';

/// Abstraction over profile data access.
abstract class ProfileRepository {
  Future<ProfileUser> getProfile();
  Future<ProfileUser> upsertProfile({String? displayName, String? avatarUrl});
}
