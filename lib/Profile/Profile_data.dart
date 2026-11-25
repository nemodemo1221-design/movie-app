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
  static List<String> availableAvatars = [
    'assets/images/avatar1.png',
    'assets/images/avatar2.png',
    'assets/images/avatar3.png',
    'assets/images/avatar4.png',
    'assets/images/avatar5.png',
    'assets/images/avatar6.png',
  ];
}
