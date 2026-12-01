import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:movie_app/firebase/firebase_initializer.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/models/profile_data.dart';

/// Cloud Firestore persistence service for user profile, Watch List, and History.
class FirebaseUserService {
  static const String _usersCollection = 'users';
  static const Duration _networkTimeout = Duration(seconds: 4);

  final FirebaseFirestore? _injectedFirestore;

  FirebaseUserService({FirebaseFirestore? firestore})
      : _injectedFirestore = firestore;

  FirebaseFirestore? get _firestore {
    if (_injectedFirestore != null) return _injectedFirestore;
    if (!FirebaseInitializer.isInitialized) return null;
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>>? get _users =>
      _firestore?.collection(_usersCollection);

  Future<ProfileData?> getUserProfile(String uid) async {
    final users = _users;
    if (users == null || uid.isEmpty) return null;

    final doc = await users.doc(uid).get().timeout(_networkTimeout);
    final data = doc.data();
    if (!doc.exists || data == null) return null;

    return ProfileData(
      name: (data['name'] as String?)?.trim().isNotEmpty == true
          ? (data['name'] as String).trim()
          : ProfileData.initial.name,
      email: (data['email'] as String?)?.trim() ?? '',
      phone: (data['phone'] as String?)?.trim() ?? '',
      avatarPath: (data['avatarPath'] as String?)?.trim().isNotEmpty == true
          ? (data['avatarPath'] as String).trim()
          : ProfileData.initial.avatarPath,
      wishList: _parseMovieList(data['wishList']),
      history: _parseMovieList(data['history']),
    );
  }

  Future<void> saveUserProfile({
    required String uid,
    required ProfileData profile,
  }) async {
    final users = _users;
    if (users == null || uid.isEmpty) return;

    await users
        .doc(uid)
        .set(
          {
            'uid': uid,
            'name': profile.name,
            'email': profile.email,
            'phone': profile.phone,
            'avatarPath': profile.avatarPath,
            'wishList': profile.wishList.map((m) => m.toJson()).toList(),
            'history': profile.history.map((m) => m.toJson()).toList(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        )
        .timeout(_networkTimeout);
  }

  Future<void> updateProfileFields({
    required String uid,
    required String name,
    required String phone,
    required String avatarPath,
  }) async {
    final users = _users;
    if (users == null || uid.isEmpty) return;

    await users
        .doc(uid)
        .set(
          {
            'uid': uid,
            'name': name,
            'phone': phone,
            'avatarPath': avatarPath,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        )
        .timeout(_networkTimeout);
  }

  Future<void> updateWishList({
    required String uid,
    required List<MovieModel> wishList,
  }) async {
    final users = _users;
    if (users == null || uid.isEmpty) return;

    await users
        .doc(uid)
        .set(
          {
            'wishList': wishList.map((m) => m.toJson()).toList(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        )
        .timeout(_networkTimeout);
  }

  Future<void> updateHistory({
    required String uid,
    required List<MovieModel> history,
  }) async {
    final users = _users;
    if (users == null || uid.isEmpty) return;

    await users
        .doc(uid)
        .set(
          {
            'history': history.map((m) => m.toJson()).toList(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        )
        .timeout(_networkTimeout);
  }

  Future<void> deleteUserProfile(String uid) async {
    final users = _users;
    if (users == null || uid.isEmpty) return;
    await users.doc(uid).delete().timeout(_networkTimeout);
  }

  List<MovieModel> _parseMovieList(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((item) => MovieModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }
}
