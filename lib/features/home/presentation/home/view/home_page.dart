import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/cubits/home_cubit.dart';
import 'package:movie_app/cubits/home_states.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_error_view.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_feed_scroll.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_shimmer.dart';
import 'package:movie_app/screens/browse/browse_screen.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';

class HomePage extends StatefulWidget {
  final bool isActive;
  final VoidCallback? onSeeMoreExplore;
  final ValueChanged<String>? onSeeMoreGenre;

  const HomePage({
    super.key,
    this.isActive = true,
    this.onSeeMoreExplore,
    this.onSeeMoreGenre,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RouteAware {
  late final HomeCubit _cubit;
  StreamSubscription<HomeNavigationAction>? _navSub;
  ModalRoute<void>? _subscribedRoute;

  @override
  void initState() {
    super.initState();
    if (!getIt.isRegistered<HomeCubit>()) {
      configureDependencies();
    }
    _cubit = getIt<HomeCubit>();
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
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MovieDetailsScreen(movieId: movie.id),
          ),
        );
      case NavigateToSeeMoreGenre(:final genre):
        if (widget.onSeeMoreGenre != null) {
          widget.onSeeMoreGenre!(genre);
        } else if (widget.onSeeMoreExplore != null) {
          widget.onSeeMoreExplore!();
        } else {
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => BrowseScreen(initialGenre: genre),
            ),
          );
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
    return HomeFeedScroll(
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
