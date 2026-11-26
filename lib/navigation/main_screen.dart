import 'package:flutter/material.dart';
import 'package:movie_app/Profile/profile_screen.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/navigation/app_bottom_nav_bar.dart';
import 'package:movie_app/screens/tab_placeholder_page.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<NavTabItem> _navItems = [
    NavTabItem(label: 'Home', iconPath: 'assets/images/home.svg'),
    NavTabItem(label: 'Search', iconPath: 'assets/images/search .svg'),
    NavTabItem(label: 'Explore', iconPath: 'assets/images/explore.svg'),
    NavTabItem(label: 'Profile', iconPath: 'assets/images/Profiel.svg'),
  ];

  late int _selectedIndex;

  late final List<Widget> _pages = [
    TabPlaceholderPage(
      title: _navItems[0].label,
      iconPath: 'assets/images/Empty.png',
    ),
    TabPlaceholderPage(
      title: _navItems[1].label,
      iconPath: 'assets/images/Empty.png',
    ),
    TabPlaceholderPage(
      title: _navItems[2].label,
      iconPath: 'assets/images/Empty.png',
    ),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, _navItems.length - 1);
  }

  void _onTabSelected(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        selectedIndex: _selectedIndex,
        onSelect: _onTabSelected,
      ),
    );
  }
}
