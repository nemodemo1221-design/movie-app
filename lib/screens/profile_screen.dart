import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/assets_manager.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/cubits/profile_state.dart';
import 'package:movie_app/repositories/history_repository.dart';
import 'package:movie_app/screens/widgets/history_movies_grid.dart';
import 'package:movie_app/screens/widgets/screen_nav_bar.dart';

/// Profile screen featuring Watch List and History tabs with a 3-column History grid.
class ProfileScreen extends StatelessWidget {
  static const String routeName = '/profile-history';

  final HistoryRepository? historyRepository;
  final bool showBottomNavBar;

  const ProfileScreen({
    super.key,
    this.historyRepository,
    this.showBottomNavBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(historyRepository: historyRepository),
      child: DefaultTabController(
        length: 2,
        initialIndex: 1,
        child: Scaffold(
          backgroundColor: AppColors.black,
          body: Column(
            children: [
              _buildTabsHeader(),
              Expanded(
                child: TabBarView(
                  children: [
                    _buildWatchListPlaceholder(),
                    BlocBuilder<ProfileCubit, ProfileState>(
                      builder: (context, state) {
                        return HistoryMoviesGrid(movies: state.historyMovies);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: ScreenNavBar.buildIfStandalone(
            context,
            selectedIndex: 3,
            showBottomNavBar: showBottomNavBar,
          ),
        ),
      ),
    );
  }

  Widget _buildTabsHeader() {
    return Container(
      color: AppColors.darkBlack,
      child: const SafeArea(
        bottom: false,
        child: TabBar(
          indicatorColor: AppColors.yellow,
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: AppColors.white,
          unselectedLabelColor: AppColors.white,
          labelStyle: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          tabs: [
            Tab(
              height: 66,
              icon: Icon(
                Icons.format_list_bulleted,
                color: AppColors.yellow,
                size: 28,
              ),
              iconMargin: EdgeInsets.only(bottom: 4),
              text: 'Watch List',
            ),
            Tab(
              height: 66,
              icon: Icon(
                Icons.folder,
                color: AppColors.yellow,
                size: 28,
              ),
              iconMargin: EdgeInsets.only(bottom: 4),
              text: 'History',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWatchListPlaceholder() {
    return Center(
      child: Image.asset(
        AssetsManager.emptyImage,
        width: 124,
        height: 124,
        fit: BoxFit.contain,
      ),
    );
  }
}
