import 'package:flutter/material.dart';

import '../../../colors/app_colors.dart';

class HomeBottomNav extends StatelessWidget {
  const HomeBottomNav({
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _icons = [
    Icons.home_rounded,
    Icons.search_rounded,
    Icons.bookmark_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 10),
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF292B2B),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 16)],
        ),
        child: Row(
          children: List.generate(_icons.length, (index) {
            final selected = index == selectedIndex;
            return Expanded(
              child: IconButton(
                tooltip: ['Home', 'Search', 'Watchlist', 'Profile'][index],
                onPressed: () => onSelected(index),
                icon: Icon(
                  _icons[index],
                  size: 21,
                  color: selected ? AppColors.yellow : AppColors.white,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
