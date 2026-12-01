import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/routes_manager.dart';

import '../widgets/genre_movies_section.dart';
import '../widgets/home_error_view.dart';
import '../widgets/home_hero_section.dart';
import '../widgets/home_shimmer.dart';
import 'home_cubit.dart';
import 'home_states.dart';

class HomePage extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onSeeMoreExplore;

  const HomePage({super.key, this.isActive = true, this.onSeeMoreExplore});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  final HomeCubit _cubit = getIt<HomeCubit>();
  StreamSubscription<HomeNavigationAction>? _navSub;
  ModalRoute<void>? _subscribedRoute;

  @override
  void initState() {
    super.initState();
    _navSub = _cubit.navigation.listen(_handleNavigation);
    _cubit.doAction(LoadHomeMoviesAction());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && route != _subscribedRoute) {
      if (_subscribedRoute != null) {
        appRouteObserver.unsubscribe(this);
      }
      _subscribedRoute = route;
      appRouteObserver.subscribe(this, route);
    }
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActive && widget.isActive) {
      _cubit.doAction(RotateGenreSectionAction());
    }
  }

  @override
  void didPopNext() {
    _cubit.doAction(RotateGenreSectionAction());
  }

  @override
  void dispose() {
    appRouteObserver.unsubscribe(this);
    _navSub?.cancel();
    _cubit.close();
    super.dispose();
  }

  void _handleNavigation(HomeNavigationAction action) {
    final toaster = getIt<Toaster>();
    switch (action) {
      case ShowHomeErrorToast(:final message):
        toaster.showError(message);
      case NavigateToMovieDetails(:final movie):
        toaster.showInfo('${movie.title} (${movie.year})');
      case NavigateToSeeMoreGenre(:final genre):
        if (widget.onSeeMoreExplore != null) {
          widget.onSeeMoreExplore!();
        } else {
          toaster.showInfo('Explore $genre movies');
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeCubit>.value(
      value: _cubit,
      child: ColoredBox(
        color: AppColors.darkBlack,
        child: BlocBuilder<HomeCubit, HomeStates>(
          builder: (context, state) => _buildBody(state),
        ),
      ),
    );
  }

  Widget _buildBody(HomeStates state) {
    final featuredRes = state.featuredResource;
    if (featuredRes.isInitial ||
        (featuredRes.isLoading && featuredRes.data == null)) {
      return const SafeArea(child: HomeShimmer());
    }
    if (featuredRes.isError && featuredRes.data == null) {
      return HomeErrorView(
        message: featuredRes.message ?? 'Could not load movies.',
        onRetry: () => _cubit.doAction(LoadHomeMoviesAction()),
      );
    }
    return _HomeFeedScroll(
      featuredMovies: featuredRes.data ?? const <MovieEntity>[],
      genreMovies: state.genreResource.data ?? const <MovieEntity>[],
      genreTitle: state.currentGenreTitle,
      isGenreLoading: state.genreResource.isLoading,
      selectedIndex: state.selectedFeaturedIndex,
      onRefresh: () => _cubit.doAction(RefreshHomeMoviesAction()),
      onSelectFeatured: (index) =>
          _cubit.doAction(SelectFeaturedMovieAction(index)),
      onMovieTap: (movie) => _cubit.doAction(TapMovieAction(movie)),
      onSeeMore: () =>
          _cubit.doAction(SeeMoreGenreAction(state.currentGenreTitle)),
    );
  }
}

class _HomeFeedScroll extends StatelessWidget {
  final List<MovieEntity> featuredMovies;
  final List<MovieEntity> genreMovies;
  final String genreTitle;
  final bool isGenreLoading;
  final int selectedIndex;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onSelectFeatured;
  final ValueChanged<MovieEntity> onMovieTap;
  final VoidCallback onSeeMore;

  const _HomeFeedScroll({
    required this.featuredMovies,
    required this.genreMovies,
    required this.genreTitle,
    required this.isGenreLoading,
    required this.selectedIndex,
    required this.onRefresh,
    required this.onSelectFeatured,
    required this.onMovieTap,
    required this.onSeeMore,
  });

  String get _activeBackdropUrl {
    if (featuredMovies.isEmpty) return '';
    final clamped = selectedIndex.clamp(0, featuredMovies.length - 1);
    final movie = featuredMovies[clamped];
    return movie.posterUrl.isNotEmpty ? movie.posterUrl : movie.backgroundUrl;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.yellow,
      backgroundColor: AppColors.grey,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Positioned.fill(
                  bottom: 224,
                  child: HeroBackdrop(imageUrl: _activeBackdropUrl),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeHeroSection(
                      featuredMovies: featuredMovies,
                      selectedIndex: selectedIndex,
                      onMovieSelected: onSelectFeatured,
                      onMovieTap: onMovieTap,
                    ),
                    GenreMoviesSection(
                      title: genreTitle,
                      movies: genreMovies,
                      isLoading: isGenreLoading,
                      onSeeMoreTap: onSeeMore,
                      onMovieTap: onMovieTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
    );
  }
}
