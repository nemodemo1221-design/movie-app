import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class FlagItem extends StatelessWidget {
  final String assetPath;
  final bool isSelected;
  final VoidCallback onTap;

  const FlagItem({
    super.key,
    required this.assetPath,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.yellow : Colors.transparent,
            width: 2.5,
          ),
        ),
        child: ClipOval(
          child: SvgPicture.asset(
            assetPath,
            width: 26,
            height: 26,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
