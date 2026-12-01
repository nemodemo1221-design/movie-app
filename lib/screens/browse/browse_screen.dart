import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/cubits/browse_cubit.dart';
import 'package:movie_app/cubits/browse_state.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/browse/widgets/browse_content.dart';
import 'package:movie_app/screens/widgets/browse_error_view.dart';
import 'package:movie_app/screens/widgets/browse_loading_view.dart';
import 'package:movie_app/screens/widgets/screen_nav_bar.dart';

/// Browse screen displaying dynamically extracted genre tabs and paginated YTS movies.
class BrowseScreen extends StatelessWidget {
  static const String routeName = '/browse';

  final MovieRepository? repository;
  final BrowseCubit? cubit;
  final String? initialGenre;
  final bool showBottomNavBar;

  const BrowseScreen({
    super.key,
    this.repository,
    this.cubit,
    this.initialGenre,
    this.showBottomNavBar = true,
  });

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      backgroundColor: AppColors.black,
      body: SafeArea(
        bottom: false,
        child: BlocBuilder<BrowseCubit, BrowseState>(
          builder: (context, state) {
            return switch (state) {
              BrowseInitial() || BrowseLoading() => const BrowseLoadingView(),
              BrowseError(:final message) => BrowseErrorView(
                  message: message,
                  onRetry: () => context.read<BrowseCubit>().fetchMovies(),
                ),
              BrowseLoaded() => BrowseContent(
                  state: state,
                  repository: repository,
                ),
            };
          },
        ),
      ),
      bottomNavigationBar: ScreenNavBar.buildIfStandalone(
        context,
        selectedIndex: 2,
        showBottomNavBar: showBottomNavBar,
      ),
    );

    if (cubit != null) {
      return BlocProvider<BrowseCubit>.value(
        value: cubit!,
        child: scaffold,
      );
    }

    return BlocProvider(
      create: (_) => BrowseCubit(repository: repository)
        ..fetchMovies(initialGenre: initialGenre),
      child: scaffold,
    );
  }
}
