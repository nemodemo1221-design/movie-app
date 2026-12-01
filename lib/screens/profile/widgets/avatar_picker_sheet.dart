import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/models/profile_data.dart';

class AvatarPickerSheet extends StatelessWidget {
  final String selectedAvatar;

  const AvatarPickerSheet({
    super.key,
    required this.selectedAvatar,
  });

  static Future<String?> show(
    BuildContext context, {
    required String selectedAvatar,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.grey,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AvatarPickerSheet(selectedAvatar: selectedAvatar),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: GridView.builder(
          shrinkWrap: true,
          itemCount: ProfileData.availableAvatars.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            final avatarPath = ProfileData.availableAvatars[index];
            final isSelected = avatarPath == selectedAvatar;

            return GestureDetector(
              onTap: () => Navigator.of(context).pop(avatarPath),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.yellow.withValues(alpha: 0.35)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.yellow,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    avatarPath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
