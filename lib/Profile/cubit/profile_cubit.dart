import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/Profile/cubit/profile_state.dart';
import 'package:movie_app/Profile/profile_data.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({ProfileData initialProfile = ProfileData.initial})
      : super(ProfileState(profile: initialProfile));

  void createAccount({
    required String name,
    required String email,
    required String phone,
    required String avatarPath,
  }) {
    emit(
      state.copyWith(
        isAuthenticated: true,
        profile: ProfileData(
          name: name.trim(),
          email: email.trim(),
          phone: phone.trim(),
          avatarPath: avatarPath,
          wishList: const [],
          history: const [],
        ),
      ),
    );
  }

  void updateProfile({
    required String name,
    required String phone,
    required String avatarPath,
  }) {
    emit(
      state.copyWith(
        profile: state.profile.copyWith(
          name: name.trim(),
          phone: phone.trim(),
          avatarPath: avatarPath,
        ),
      ),
    );
  }

  void selectAvatar(String avatarPath) {
    emit(
      state.copyWith(
        profile: state.profile.copyWith(avatarPath: avatarPath),
      ),
    );
  }

  void toggleWishList(ProfileMovie movie) {
    final current = List<ProfileMovie>.from(state.profile.wishList);
    final existingIndex = current.indexWhere((item) => item.id == movie.id);
    if (existingIndex >= 0) {
      current.removeAt(existingIndex);
    } else {
      current.insert(0, movie);
    }
    emit(
      state.copyWith(
        profile: state.profile.copyWith(
          wishList: List<ProfileMovie>.unmodifiable(current),
        ),
      ),
    );
  }

  void addToWishList(ProfileMovie movie) {
    final current = state.profile.wishList;
    if (current.any((item) => item.id == movie.id)) return;
    emit(
      state.copyWith(
        profile: state.profile.copyWith(
          wishList: List<ProfileMovie>.unmodifiable([movie, ...current]),
        ),
      ),
    );
  }

  void removeFromWishList(String movieId) {
    final updated = state.profile.wishList
        .where((item) => item.id != movieId)
        .toList(growable: false);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(wishList: updated),
      ),
    );
  }

  void addToHistory(ProfileMovie movie) {
    final filtered = state.profile.history
        .where((item) => item.id != movie.id)
        .toList(growable: false);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(
          history: List<ProfileMovie>.unmodifiable([movie, ...filtered]),
        ),
      ),
    );
  }

  void removeFromHistory(String movieId) {
    final updated = state.profile.history
        .where((item) => item.id != movieId)
        .toList(growable: false);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(history: updated),
      ),
    );
  }

  void clearHistory() {
    emit(
      state.copyWith(
        profile: state.profile.copyWith(history: const []),
      ),
    );
  }

  void exitProfile() {
    emit(
      const ProfileState(
        profile: ProfileData.initial,
        isAuthenticated: false,
      ),
    );
  }
}
