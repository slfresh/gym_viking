import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gymviking/src/features/profile/application/repository_providers.dart';
import 'package:gymviking/src/features/profile/domain/profile_repository.dart';
import 'package:gymviking/src/features/profile/domain/profile_user.dart';

class ProfileWorkoutSummary {
  const ProfileWorkoutSummary({
    required this.title,
    required this.date,
    this.avatarUrl,
  });

  final String title;
  final DateTime date;
  final String? avatarUrl;
}

class ProfileState {
  const ProfileState({
    this.profile,
    this.error,
    this.isSaving = false,
    this.workoutsCount = 0,
    this.followers = 0,
    this.following = 0,
    this.hoursThisWeek = 0,
    this.recentWorkouts = const [],
  });

  final ProfileUser? profile;
  final Object? error;
  final bool isSaving;
  final int workoutsCount;
  final int followers;
  final int following;
  final double hoursThisWeek;
  final List<ProfileWorkoutSummary> recentWorkouts;

  ProfileState copyWith({
    ProfileUser? profile,
    Object? Function()? error,
    bool? isSaving,
    int? workoutsCount,
    int? followers,
    int? following,
    double? hoursThisWeek,
    List<ProfileWorkoutSummary>? recentWorkouts,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      error: error == null ? this.error : error(),
      isSaving: isSaving ?? this.isSaving,
      workoutsCount: workoutsCount ?? this.workoutsCount,
      followers: followers ?? this.followers,
      following: following ?? this.following,
      hoursThisWeek: hoursThisWeek ?? this.hoursThisWeek,
      recentWorkouts: recentWorkouts ?? this.recentWorkouts,
    );
  }
}

class ProfileController extends AutoDisposeAsyncNotifier<ProfileState> {
  ProfileRepository get _repository => ref.read(profileRepositoryProvider);

  @override
  Future<ProfileState> build() async {
    final repository = ref.watch(profileRepositoryProvider);
    final profile = await repository.getProfile();
    return ProfileState(profile: profile);
  }

  Future<void> refreshProfile() async {
    final profile = await _repository.getProfile();
    state = AsyncData(
      (state.value ?? const ProfileState()).copyWith(
        profile: profile,
        error: () => null,
      ),
    );
  }

  Future<bool> saveProfile({String? displayName, String? avatarUrl}) async {
    final previous = state.value ?? const ProfileState();
    state = AsyncData(previous.copyWith(isSaving: true, error: () => null));

    try {
      final profile = await _repository.upsertProfile(
        displayName: displayName,
        avatarUrl: avatarUrl,
      );
      state = AsyncData(
        previous.copyWith(profile: profile, isSaving: false, error: () => null),
      );
      return true;
    } catch (error) {
      state = AsyncData(previous.copyWith(isSaving: false, error: () => error));
      return false;
    }
  }
}
