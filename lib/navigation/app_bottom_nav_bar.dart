import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:movie_app/colors/app_colors.dart';

class NavTabItem {
  final String label;
  final String iconPath;

  const NavTabItem({
    required this.label,
    required this.iconPath,
  });
}

class AppBottomNavBar extends StatelessWidget {
  final List<NavTabItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const AppBottomNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 60,
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
        decoration: BoxDecoration(
          color: AppColors.grey,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = selectedIndex == index;
            return IconButton(
              tooltip: item.label,
              onPressed: () => onSelect(index),
              icon: SvgPicture.asset(
                item.iconPath,
                width: 24,
                height: 24,
                colorFilter: ColorFilter.mode(
                  isSelected ? AppColors.yellow : AppColors.white,
                  BlendMode.srcIn,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
