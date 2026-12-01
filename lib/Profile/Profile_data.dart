class ProfileData {
  final String name;
  final String phone;
  final String avatarPath;
  final int wishListCount;
  final int historyCount;

  const ProfileData({
    required this.name,
    this.phone = '',
    required this.avatarPath,
    required this.wishListCount,
    required this.historyCount,
  });

  ProfileData copyWith({
    String? name,
    String? phone,
    String? avatarPath,
    int? wishListCount,
    int? historyCount,
  }) {
    return ProfileData(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      avatarPath: avatarPath ?? this.avatarPath,
      wishListCount: wishListCount ?? this.wishListCount,
      historyCount: historyCount ?? this.historyCount,
    );
  }

  static const ProfileData initial = ProfileData(
    name: 'John Safwat',
    phone: '01200000000',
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
