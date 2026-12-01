import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/models/movie_model.dart';

class ProfileData {
  final String name;
  final String email;
  final String phone;
  final String avatarPath;
  final List<MovieModel> wishList;
  final List<MovieModel> history;

  const ProfileData({
    required this.name,
    required this.avatarPath,
    this.email = '',
    this.phone = '',
    this.wishList = const [],
    this.history = const [],
  });

  int get wishListCount => wishList.length;
  int get historyCount => history.length;

  ProfileData copyWith({
    String? name,
    String? email,
    String? phone,
    String? avatarPath,
    List<MovieModel>? wishList,
    List<MovieModel>? history,
  }) {
    return ProfileData(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarPath: avatarPath ?? this.avatarPath,
      wishList: wishList ?? this.wishList,
      history: history ?? this.history,
    );
  }

  static const ProfileData initial = ProfileData(
    name: 'John Safwat',
    avatarPath: AssetsManager.avatar9,
  );

  static const List<String> availableAvatars = [
    AssetsManager.avatar1,
    AssetsManager.avatar2,
    AssetsManager.avatar3,
    AssetsManager.avatar4,
    AssetsManager.avatar5,
    AssetsManager.avatar6,
    AssetsManager.avatar7,
    AssetsManager.avatar8,
    AssetsManager.avatar9,
  ];
}
