import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/cubits/browse_cubit.dart';
import 'package:movie_app/features/home/presentation/home/view/home_page.dart';
import 'package:movie_app/features/home/presentation/search/view/search_page.dart';
import 'package:movie_app/models/nav_tab_item.dart';
import 'package:movie_app/navigation/app_bottom_nav_bar.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/browse/browse_screen.dart';
import 'package:movie_app/screens/profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  static const String routeName = '/home';

  final int initialIndex;
  final MovieRepository? browseRepository;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
    this.browseRepository,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const List<NavTabItem> _navItems = [
    NavTabItem(label: 'Home', iconPath: AssetsManager.homeIcon),
    NavTabItem(label: 'Search', iconPath: AssetsManager.searchIcon),
    NavTabItem(label: 'Explore', iconPath: AssetsManager.exploreIcon),
    NavTabItem(label: 'Profile', iconPath: AssetsManager.profileImage),
  ];

  late int _selectedIndex;
  late final BrowseCubit _browseCubit;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex.clamp(0, _navItems.length - 1);
    _browseCubit = BrowseCubit(repository: widget.browseRepository)
      ..fetchMovies();
  }

  @override
  void dispose() {
    _browseCubit.close();
    super.dispose();
  }

  void _onTabSelected(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  void _onSeeMoreGenre(String genre) {
    _browseCubit.selectGenre(genre);
    _onTabSelected(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.darkBlack,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          HomePage(
            isActive: _selectedIndex == 0,
            onSeeMoreGenre: _onSeeMoreGenre,
          ),
          const SearchPage(),
          BrowseScreen(
            cubit: _browseCubit,
            repository: widget.browseRepository,
            showBottomNavBar: false,
          ),
          const ProfileScreen(showBottomNavBar: false),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        items: _navItems,
        selectedIndex: _selectedIndex,
        onSelect: _onTabSelected,
      ),
    );
  }
}
