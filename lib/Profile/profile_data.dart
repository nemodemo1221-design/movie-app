
class ProfileData {
  final String name;
  final String avatarPath;
  final int wishListCount;
  final int historyCount;
  final String phone;

  const ProfileData({
    required this.name,
    required this.avatarPath,
    required this.wishListCount,
    required this.historyCount,
    this.phone = '',
  });

  ProfileData copyWith({
    String? name,
    String? avatarPath,
    int? wishListCount,
    int? historyCount,
    String? phone,
  }) {
    return ProfileData(
      name: name ?? this.name,
      avatarPath: avatarPath ?? this.avatarPath,
      wishListCount: wishListCount ?? this.wishListCount,
      historyCount: historyCount ?? this.historyCount,
      phone: phone ?? this.phone,
    );
  }

  static const ProfileData initial = ProfileData(
    name: 'John Safwat',
    avatarPath: 'assets/images/avatar  9.png',
    wishListCount: 12,
    historyCount: 10,
  );

  static List<String> availableAvatars = [
    'assets/images/avatar1.png',
    'assets/images/avatar2.png',
    'assets/images/avatar3.png',
    'assets/images/avatar4.png',
    'assets/images/avatar5.png',
    'assets/images/avatar6.png',
  ];
}
