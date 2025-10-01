import 'package:gymviking/src/features/profile/data/profile_auth_data_source.dart';
import 'package:gymviking/src/features/profile/data/profile_table_data_source.dart';
import 'package:gymviking/src/features/profile/domain/profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._authDataSource, this._tableDataSource);

  final ProfileAuthDataSource _authDataSource;
  final ProfileTableDataSource _tableDataSource;

  Future<ProfileAuthInfo> _requireUser() async {
    final info = await _authDataSource.currentUser();
    if (info == null) {
      throw StateError('No authenticated user available');
    }
    return info;
  }

  @override
  Future<ProfileUser> getProfile() async {
    final user = await _requireUser();

    final response = await _tableDataSource.fetchProfileById(user.id);

    if (response == null) {
      return ProfileUser(id: user.id, email: user.email);
    }

    return ProfileUser(
      id: user.id,
      email: user.email,
      displayName: response['display_name'] as String?,
      avatarUrl: response['avatar_url'] as String?,
    );
  }

  @override
  Future<ProfileUser> upsertProfile({
    String? displayName,
    String? avatarUrl,
  }) async {
    final user = await _requireUser();

    final payload = {
      'id': user.id,
      'email': user.email,
      'display_name': displayName,
      'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _tableDataSource.upsertProfile(payload);
    return ProfileUser(
      id: user.id,
      email: user.email,
      displayName: displayName,
      avatarUrl: avatarUrl,
    );
  }
}
