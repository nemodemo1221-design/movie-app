import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:movie_app/firebase/firebase_initializer.dart';
import 'package:movie_app/firebase/firebase_options.dart';

/// Exception thrown when a Firebase Authentication operation fails.
class FirebaseAuthFailure implements Exception {
  final String message;

  const FirebaseAuthFailure(this.message);

  @override
  String toString() => message;
}

/// Real Firebase Authentication wrapper for sign-in, registration, password reset, and account deletion.
class FirebaseAuthService {
  final FirebaseAuth? _injectedAuth;
  static bool _googleInitialized = false;

  FirebaseAuthService({FirebaseAuth? auth}) : _injectedAuth = auth;

  FirebaseAuth? get _auth {
    if (_injectedAuth != null) return _injectedAuth;
    if (!FirebaseInitializer.isInitialized) return null;
    return FirebaseAuth.instance;
  }

  User? get currentUser => _auth?.currentUser;

  bool get isSignedIn => currentUser != null;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth();
    try {
      return await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthFailure(_mapAuthError(error));
    } catch (_) {
      throw const FirebaseAuthFailure(
        'Unable to sign in right now. Please try again.',
      );
    }
  }

  Future<UserCredential> registerWithEmail({
    required String name,
    required String email,
    required String password,
    String? avatarPath,
  }) async {
    final auth = _requireAuth();
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      if (avatarPath != null && avatarPath.isNotEmpty) {
        await credential.user?.updatePhotoURL(avatarPath);
      }
      return credential;
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthFailure(_mapAuthError(error));
    } catch (_) {
      throw const FirebaseAuthFailure(
        'Unable to create account right now. Please try again.',
      );
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    final auth = _requireAuth();
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: DefaultFirebaseOptions.googleWebClientId,
        );
        _googleInitialized = true;
      }

      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const FirebaseAuthFailure(
          'Google Sign-In did not return an ID token.',
        );
      }

      String? accessToken;
      try {
        final authorization = await account.authorizationClient
            .authorizationForScopes(const ['email', 'profile']);
        accessToken = authorization?.accessToken;
      } catch (error) {
        debugPrint('Google authorization scopes skipped: $error');
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
        accessToken: accessToken,
      );
      return await auth.signInWithCredential(credential);
    } on FirebaseAuthFailure {
      rethrow;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw const FirebaseAuthFailure('Google Sign-In was cancelled.');
      }
      throw FirebaseAuthFailure(
        error.description ?? 'Google Sign-In failed (${error.code.name}).',
      );
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthFailure(_mapAuthError(error));
    } catch (error) {
      debugPrint('Google Sign-In error: $error');
      throw const FirebaseAuthFailure(
        'Google Sign-In failed. Please try again.',
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final auth = _requireAuth();
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthFailure(_mapAuthError(error));
    } catch (_) {
      throw const FirebaseAuthFailure(
        'Unable to send reset email right now. Please try again.',
      );
    }
  }

  Future<void> signOut() async {
    if (_googleInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (error) {
        debugPrint('Google sign-out skipped: $error');
      }
    }
    final auth = _auth;
    if (auth == null) return;
    await auth.signOut();
  }

  Future<void> deleteCurrentUser() async {
    final user = currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw FirebaseAuthFailure(_mapAuthError(error));
    }
  }

  FirebaseAuth _requireAuth() {
    final auth = _auth;
    if (auth == null) {
      throw const FirebaseAuthFailure(
        'Firebase is not configured for this platform.',
      );
    }
    return auth;
  }

  String _mapAuthError(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => 'The email address is invalid.',
      'user-disabled' => 'This account has been disabled.',
      'user-not-found' => 'No account found with this email.',
      'wrong-password' ||
      'invalid-credential' =>
        'Incorrect email or password.',
      'email-already-in-use' =>
        'An account already exists with this email.',
      'weak-password' => 'Please choose a stronger password.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' =>
        'No internet connection. Please check your network.',
      'requires-recent-login' =>
        'Please log in again before deleting your account.',
      _ => error.message ?? 'Authentication failed. Please try again.',
    };
  }
}
