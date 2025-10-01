import 'package:equatable/equatable.dart';

/// Immutable representation of a user profile.
class ProfileUser extends Equatable {
  const ProfileUser({
    required this.id,
    required this.email,
    this.displayName,
    this.avatarUrl,
  });

  final String id;
  final String email;
  final String? displayName;
  final String? avatarUrl;

  ProfileUser copyWith({String? displayName, String? avatarUrl}) {
    return ProfileUser(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  List<Object?> get props => [id, email, displayName, avatarUrl];
}
