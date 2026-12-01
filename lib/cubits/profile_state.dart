import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/models/profile_data.dart';

/// State for the authenticated user profile, Watch List, and History.
class ProfileState {
  final String? uid;
  final ProfileData profile;
  final bool isAuthenticated;
  final bool isLoading;
  final String? errorMessage;

  const ProfileState({
    this.uid,
    this.profile = ProfileData.initial,
    this.isAuthenticated = false,
    this.isLoading = false,
    this.errorMessage,
  });

  List<MovieModel> get wishListMovies => profile.wishList;
  List<MovieModel> get historyMovies => profile.history;

  ProfileState copyWith({
    String? uid,
    bool clearUid = false,
    ProfileData? profile,
    bool? isAuthenticated,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      uid: clearUid ? null : (uid ?? this.uid),
      profile: profile ?? this.profile,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
