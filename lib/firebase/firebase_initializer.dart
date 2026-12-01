import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:movie_app/firebase/firebase_options.dart';

/// Handles Firebase initialization safely across supported and unsupported platforms.
class FirebaseInitializer {
  const FirebaseInitializer._();

  static bool _isInitialized = false;

  static bool get isInitialized => _isInitialized || Firebase.apps.isNotEmpty;

  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _isInitialized = true;
        return;
      }
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
    } on UnsupportedError catch (error) {
      _isInitialized = false;
      debugPrint('Firebase skipped on unsupported platform: $error');
    } catch (error) {
      _isInitialized = false;
      debugPrint('Firebase initialization failed: $error');
    }
  }
}
