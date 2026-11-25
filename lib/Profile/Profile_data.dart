class ProfileData {
  final String name;
  final String avatarPath;
  final int wishListCount;
  final int historyCount;

  const ProfileData({
    required this.name,
    required this.avatarPath,
    required this.wishListCount,
    required this.historyCount,
  });

  static const ProfileData initial = ProfileData(
    name: 'John Safwat',
    avatarPath: 'assets/images/avatar  9.png',
    wishListCount: 12,
    historyCount: 10,
  );
}
