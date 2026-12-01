import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/cubits/profile_state.dart';
import 'package:movie_app/models/profile_data.dart';
import 'package:movie_app/repositories/history_repository.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/profile/update_profile_screen.dart';
import 'package:movie_app/screens/profile/widgets/history_movies_grid.dart';
import 'package:movie_app/screens/profile/widgets/profile_stat_column.dart';
import 'package:movie_app/screens/widgets/screen_nav_bar.dart';

class ProfileScreen extends StatefulWidget {
  static const String routeName = '/profile';

  final ProfileData profileData;
  final HistoryRepository? historyRepository;
  final MovieRepository? movieRepository;
  final bool showBottomNavBar;

  const ProfileScreen({
    super.key,
    this.profileData = ProfileData.initial,
    this.historyRepository,
    this.movieRepository,
    this.showBottomNavBar = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openEditProfile(
    BuildContext context,
    ProfileData profile,
  ) async {
    await Navigator.of(context).push<ProfileData>(
      MaterialPageRoute<ProfileData>(
        builder: (_) => UpdateProfileScreen(profileData: profile),
      ),
    );
  }

  Future<void> _onExitPressed(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<ProfileCubit>().exitProfile();
    if (!mounted) return;
    navigator.pushNamedAndRemoveUntil(
      RoutesManager.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final existingCubit = AppCubits.maybeProfile(context);
    if (existingCubit != null) {
      return _buildScaffold(context);
    }

    return BlocProvider(
      create: (_) => ProfileCubit(
        historyRepository: widget.historyRepository,
        initialProfile: widget.profileData,
      ),
      child: Builder(builder: _buildScaffold),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        return Scaffold(
          backgroundColor: AppColors.black,
          body: Column(
            children: [
              _buildHeaderSection(context, profile),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    HistoryMoviesGrid(
                      movies: state.wishListMovies,
                      repository: widget.movieRepository,
                    ),
                    HistoryMoviesGrid(
                      movies: state.historyMovies,
                      repository: widget.movieRepository,
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: ScreenNavBar.buildIfStandalone(
            context,
            selectedIndex: 3,
            showBottomNavBar: widget.showBottomNavBar,
          ),
        );
      },
    );
  }

  Widget _buildHeaderSection(BuildContext context, ProfileData profile) {
    return Container(
      color: AppColors.grey,
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          profile.avatarPath,
                          width: 96,
                          height: 96,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        profile.name,
                        style: const TextStyle(
                          color: AppColors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: ProfileStatColumn(
                      count: profile.wishListCount,
                      label: 'Wish List',
                    ),
                  ),
                  Expanded(
                    child: ProfileStatColumn(
                      count: profile.historyCount,
                      label: 'History',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () => _openEditProfile(context, profile),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.yellow,
                        foregroundColor: AppColors.black,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Edit Profile',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 1,
                    child: ElevatedButton(
                      onPressed: () => _onExitPressed(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.red,
                        foregroundColor: AppColors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Exit',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.exit_to_app, size: 22),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TabBar(
              controller: _tabController,
              indicatorColor: AppColors.yellow,
              indicatorWeight: 3,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.white,
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              tabs: const [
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
          ],
        ),
      ),
    );
  }
}
