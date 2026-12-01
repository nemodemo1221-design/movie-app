import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/models/nav_tab_item.dart';
import 'package:movie_app/navigation/app_bottom_nav_bar.dart';
import 'package:movie_app/navigation/main_screen.dart';
import 'package:movie_app/screens/browse/browse_screen.dart';
import 'package:movie_app/screens/profile/profile_screen.dart';

/// Shared bottom navigation bar wrapper for standalone screens.
class ScreenNavBar extends StatelessWidget {
  static const List<NavTabItem> items = [
    NavTabItem(label: 'Home', iconPath: AssetsManager.homeIcon),
    NavTabItem(label: 'Search', iconPath: AssetsManager.searchIcon),
    NavTabItem(label: 'Explore', iconPath: AssetsManager.exploreIcon),
    NavTabItem(label: 'Profile', iconPath: AssetsManager.profileImage),
  ];

  final int selectedIndex;
  final bool enabled;

  const ScreenNavBar({
    super.key,
    required this.selectedIndex,
    this.enabled = true,
  });

  /// Returns `null` when hidden or embedded inside [MainScreen].
  static Widget? buildIfStandalone(
    BuildContext context, {
    required int selectedIndex,
    required bool showBottomNavBar,
  }) {
    final isEmbedded =
        context.findAncestorWidgetOfExactType<MainScreen>() != null;
    if (!showBottomNavBar || isEmbedded) return null;
    return ScreenNavBar(selectedIndex: selectedIndex);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomNavBar(
      items: items,
      selectedIndex: selectedIndex,
      onSelect: (index) => _handleNavigation(context, index),
    );
  }

  void _handleNavigation(BuildContext context, int index) {
    if (!enabled || index == selectedIndex) return;
    switch (index) {
      case 0:
      case 1:
        Navigator.of(context).pushReplacementNamed(
          RoutesManager.home,
          arguments: index,
        );
      case 2:
        Navigator.of(context).pushReplacementNamed(BrowseScreen.routeName);
      case 3:
        Navigator.of(context).pushReplacementNamed(ProfileScreen.routeName);
    }
  }
}
