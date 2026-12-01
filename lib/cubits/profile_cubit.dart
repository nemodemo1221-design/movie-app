import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/cubits/profile_state.dart';
import 'package:movie_app/firebase/firebase_auth_service.dart';
import 'package:movie_app/firebase/firebase_user_service.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/models/profile_data.dart';
import 'package:movie_app/repositories/history_repository.dart';

/// Cubit managing Firebase user session, profile data, Watch List, and History.
class ProfileCubit extends Cubit<ProfileState> {
  final FirebaseAuthService _authService;
  final FirebaseUserService _userService;
  bool _sessionSuperseded = false;

  ProfileCubit({
    FirebaseAuthService? authService,
    FirebaseUserService? userService,
    HistoryRepository? historyRepository,
    ProfileData initialProfile = ProfileData.initial,
  })  : _authService = authService ?? FirebaseAuthService(),
        _userService = userService ?? FirebaseUserService(),
        super(
          ProfileState(
            profile: initialProfile.copyWith(
              history: initialProfile.history.isNotEmpty
                  ? initialProfile.history
                  : (historyRepository?.getHistoryMovies() ?? const []),
            ),
          ),
        ) {
    unawaited(restoreSession());
  }

  /// Restores the current Firebase Auth user and loads their Firestore profile.
  Future<void> restoreSession() async {
    final user = _authService.currentUser;
    if (user == null) return;

    ProfileData? stored;
    try {
      stored = await _userService.getUserProfile(user.uid);
    } catch (error) {
      debugPrint('Failed to read Firestore profile: $error');
    }
    if (isClosed || _sessionSuperseded) return;

    final fallbackAvatar = _resolveAvatar(user.photoURL);
    final profile = stored ??
        ProfileData(
          name: (user.displayName?.trim().isNotEmpty == true)
              ? user.displayName!.trim()
              : ProfileData.initial.name,
          email: user.email ?? '',
          phone: user.phoneNumber ?? '',
          avatarPath: fallbackAvatar,
        );

    if (stored == null) {
      try {
        await _userService.saveUserProfile(uid: user.uid, profile: profile);
      } catch (error) {
        debugPrint('Failed to save initial Firestore profile: $error');
      }
    }

    if (isClosed || _sessionSuperseded) return;
    emit(
      state.copyWith(
        uid: user.uid,
        isAuthenticated: true,
        profile: profile,
        clearError: true,
      ),
    );
  }

  /// Registers a new user with Firebase Auth and saves their profile to Firestore.
  Future<bool> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String avatarPath,
  }) async {
    _sessionSuperseded = true;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final credential = await _authService.registerWithEmail(
        name: name,
        email: email,
        password: password,
      );
      await credential.user?.updatePhotoURL(avatarPath);
      final uid = credential.user?.uid ?? _authService.currentUser?.uid;
      final profile = ProfileData(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        avatarPath: avatarPath,
        wishList: const [],
        history: const [],
      );
      if (uid != null && uid.isNotEmpty) {
        try {
          await _userService.saveUserProfile(uid: uid, profile: profile);
        } catch (error) {
          debugPrint('Failed to save Firestore profile on register: $error');
        }
      }
      if (isClosed) return false;
      emit(
        state.copyWith(
          uid: uid,
          isAuthenticated: true,
          isLoading: false,
          profile: profile,
          clearError: true,
        ),
      );
      return true;
    } on FirebaseAuthFailure catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: error.message));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Registration failed. Please try again.',
          ),
        );
      }
      return false;
    }
  }

  /// Signs in an existing user with Firebase Auth and loads their Firestore data.
  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _sessionSuperseded = true;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final credential = await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      final user = credential.user ?? _authService.currentUser;
      final uid = user?.uid ?? '';

      ProfileData? stored;
      if (uid.isNotEmpty) {
        try {
          stored = await _userService.getUserProfile(uid);
        } catch (error) {
          debugPrint('Failed to read Firestore profile on login: $error');
        }
      }

      final profile = stored ??
          ProfileData(
            name: (user?.displayName?.trim().isNotEmpty == true)
                ? user!.displayName!.trim()
                : ProfileData.initial.name,
            email: user?.email ?? email.trim(),
            phone: user?.phoneNumber ?? '',
            avatarPath: _resolveAvatar(user?.photoURL),
          );

      if (uid.isNotEmpty && stored == null) {
        try {
          await _userService.saveUserProfile(uid: uid, profile: profile);
        } catch (error) {
          debugPrint('Failed to save Firestore profile on login: $error');
        }
      }

      if (isClosed) return false;
      emit(
        state.copyWith(
          uid: uid.isEmpty ? null : uid,
          isAuthenticated: true,
          isLoading: false,
          profile: profile,
          clearError: true,
        ),
      );
      return true;
    } on FirebaseAuthFailure catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: error.message));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Sign-in failed. Please try again.',
          ),
        );
      }
      return false;
    }
  }

  /// Signs in with Google via Firebase Auth and syncs the Firestore user profile.
  Future<bool> loginWithGoogle() async {
    _sessionSuperseded = true;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final credential = await _authService.signInWithGoogle();
      final user = credential.user ?? _authService.currentUser;
      final uid = user?.uid ?? '';

      ProfileData? stored;
      if (uid.isNotEmpty) {
        try {
          stored = await _userService.getUserProfile(uid);
        } catch (error) {
          debugPrint('Failed to read Firestore profile on Google login: $error');
        }
      }

      final profile = stored ??
          ProfileData(
            name: (user?.displayName?.trim().isNotEmpty == true)
                ? user!.displayName!.trim()
                : ProfileData.initial.name,
            email: user?.email ?? '',
            phone: user?.phoneNumber ?? '',
            avatarPath: _resolveAvatar(user?.photoURL),
          );

      if (uid.isNotEmpty && stored == null) {
        try {
          await _userService.saveUserProfile(uid: uid, profile: profile);
        } catch (error) {
          debugPrint(
            'Failed to save Firestore profile on Google login: $error',
          );
        }
      }

      if (isClosed) return false;
      emit(
        state.copyWith(
          uid: uid.isEmpty ? null : uid,
          isAuthenticated: true,
          isLoading: false,
          profile: profile,
          clearError: true,
        ),
      );
      return true;
    } on FirebaseAuthFailure catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: error.message));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Google Sign-In failed. Please try again.',
          ),
        );
      }
      return false;
    }
  }

  /// Sends a password reset email through Firebase Auth.
  Future<bool> sendPasswordReset(String email) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _authService.sendPasswordResetEmail(email);
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, clearError: true));
      }
      return true;
    } on FirebaseAuthFailure catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: error.message));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Unable to send reset email.',
          ),
        );
      }
      return false;
    }
  }

  /// Updates profile fields in state, Firebase Auth, and Firestore.
  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String avatarPath,
  }) async {
    _sessionSuperseded = true;
    final trimmedName = name.trim();
    final trimmedPhone = phone.trim();

    emit(
      state.copyWith(
        profile: state.profile.copyWith(
          name: trimmedName,
          phone: trimmedPhone,
          avatarPath: avatarPath,
        ),
        clearError: true,
      ),
    );

    final uid = _activeUid;
    if (uid == null) return true;
    try {
      await _authService.currentUser
          ?.updateDisplayName(trimmedName)
          .timeout(const Duration(seconds: 4));
      await _authService.currentUser
          ?.updatePhotoURL(avatarPath)
          .timeout(const Duration(seconds: 4));
    } catch (error) {
      debugPrint('Failed to update Firebase Auth profile: $error');
    }

    unawaited(
      _userService
          .updateProfileFields(
            uid: uid,
            name: trimmedName,
            phone: trimmedPhone,
            avatarPath: avatarPath,
          )
          .catchError(
            (Object error) =>
                debugPrint('Failed to persist profile update to Firestore: $error'),
          ),
    );
    return true;
  }

  void selectAvatar(String avatarPath) {
    emit(
      state.copyWith(
        profile: state.profile.copyWith(avatarPath: avatarPath),
      ),
    );
  }

  bool isInWishList(int movieId) {
    return state.profile.wishList.any((item) => item.id == movieId);
  }

  /// Adds or removes [movie] from the Watch List and persists to Firestore.
  bool toggleWishList(MovieModel movie) {
    final current = List<MovieModel>.from(state.profile.wishList);
    final existingIndex = current.indexWhere((item) => item.id == movie.id);
    final added = existingIndex < 0;
    if (existingIndex >= 0) {
      current.removeAt(existingIndex);
    } else {
      current.insert(0, movie);
    }
    final updatedWishList = List<MovieModel>.unmodifiable(current);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(wishList: updatedWishList),
      ),
    );
    _syncWishList(updatedWishList);
    return added;
  }

  void addToWishList(MovieModel movie) {
    final current = state.profile.wishList;
    if (current.any((item) => item.id == movie.id)) return;
    final updatedWishList = List<MovieModel>.unmodifiable([movie, ...current]);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(wishList: updatedWishList),
      ),
    );
    _syncWishList(updatedWishList);
  }

  void removeFromWishList(int movieId) {
    final updatedWishList = state.profile.wishList
        .where((item) => item.id != movieId)
        .toList(growable: false);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(wishList: updatedWishList),
      ),
    );
    _syncWishList(updatedWishList);
  }

  /// Records [movie] in watched History and persists to Firestore.
  void addToHistory(MovieModel movie) {
    final filtered = state.profile.history
        .where((item) => item.id != movie.id)
        .toList(growable: false);
    final updatedHistory = List<MovieModel>.unmodifiable([movie, ...filtered]);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(history: updatedHistory),
      ),
    );
    _syncHistory(updatedHistory);
  }

  void removeFromHistory(int movieId) {
    final updatedHistory = state.profile.history
        .where((item) => item.id != movieId)
        .toList(growable: false);
    emit(
      state.copyWith(
        profile: state.profile.copyWith(history: updatedHistory),
      ),
    );
    _syncHistory(updatedHistory);
  }

  void clearHistory() {
    emit(
      state.copyWith(
        profile: state.profile.copyWith(history: const []),
      ),
    );
    _syncHistory(const []);
  }

  /// Signs out of Firebase Auth and clears local session state.
  Future<void> exitProfile() async {
    _sessionSuperseded = true;
    try {
      await _authService.signOut();
    } catch (error) {
      debugPrint('Failed to sign out: $error');
    }
    if (isClosed) return;
    emit(const ProfileState());
  }

  /// Deletes the user's Firestore document and Firebase Auth account.
  Future<bool> deleteAccount() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final uid = _activeUid;
    try {
      if (uid != null) {
        try {
          await _userService.deleteUserProfile(uid);
        } catch (error) {
          debugPrint('Failed to delete Firestore profile: $error');
        }
      }
      await _authService.deleteCurrentUser();
      if (!isClosed) {
        emit(const ProfileState());
      }
      return true;
    } on FirebaseAuthFailure catch (error) {
      if (!isClosed) {
        emit(state.copyWith(isLoading: false, errorMessage: error.message));
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: 'Unable to delete account right now.',
          ),
        );
      }
      return false;
    }
  }

  String? get _activeUid {
    final uid = state.uid ?? _authService.currentUser?.uid;
    if (uid == null || uid.isEmpty) return null;
    return uid;
  }

  String _resolveAvatar(String? photoUrl) {
    if (photoUrl != null && ProfileData.availableAvatars.contains(photoUrl)) {
      return photoUrl;
    }
    return ProfileData.initial.avatarPath;
  }

  void _syncWishList(List<MovieModel> wishList) {
    final uid = _activeUid;
    if (uid == null) return;
    unawaited(
      _userService.updateWishList(uid: uid, wishList: wishList).catchError(
        (Object error) => debugPrint('Failed to sync Watch List: $error'),
      ),
    );
  }

  void _syncHistory(List<MovieModel> history) {
    final uid = _activeUid;
    if (uid == null) return;
    unawaited(
      _userService.updateHistory(uid: uid, history: history).catchError(
        (Object error) => debugPrint('Failed to sync History: $error'),
      ),
    );
  }
}
