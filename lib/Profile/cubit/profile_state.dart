import 'package:movie_app/Profile/profile_data.dart';

class ProfileState {
  final ProfileData profile;
  final bool isAuthenticated;

  const ProfileState({
    this.profile = ProfileData.initial,
    this.isAuthenticated = false,
  });

  ProfileState copyWith({
    ProfileData? profile,
    bool? isAuthenticated,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}
