import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/widgets/movie_poster_card.dart';
import 'package:movie_app/cubits/browse_cubit.dart';
import 'package:movie_app/cubits/browse_state.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/movie_details_screen.dart';
import 'package:movie_app/screens/widgets/browse_status_views.dart';
import 'package:movie_app/screens/widgets/genre_tab_bar.dart';
import 'package:movie_app/screens/widgets/screen_nav_bar.dart';

/// Browse screen displaying dynamically extracted genre tabs and paginated YTS movies.
class BrowseScreen extends StatelessWidget {
  static const String routeName = '/browse';

  final MovieRepository? repository;
  final bool showBottomNavBar;

  const BrowseScreen({
    super.key,
    this.repository,
    this.showBottomNavBar = true,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BrowseCubit(repository: repository)..fetchMovies(),
      child: Scaffold(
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
                BrowseLoaded() => _BrowseContent(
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
      ),
    );
  }
}

class _BrowseContent extends StatelessWidget {
  final BrowseLoaded state;
  final MovieRepository? repository;

  const _BrowseContent({
    required this.state,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BrowseCubit>();

    return Column(
      children: [
        const SizedBox(height: 12),
        GenreTabBar(
          genres: state.genres,
          selectedGenre: state.selectedGenre,
          onSelect: cubit.selectGenre,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _buildBody(context, cubit),
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context, BrowseCubit cubit) {
    if (state.isLoadingGenre) {
      return const BrowseLoadingView();
    }

    if (state.filteredMovies.isEmpty) {
      return BrowseEmptyView(
        message: 'No movies found in ${state.selectedGenre}',
      );
    }

    return _PaginatedMoviesGrid(
      movies: state.filteredMovies,
      isLoadingMore: state.isLoadingMore,
      onRefresh: cubit.fetchMovies,
      onLoadMore: cubit.loadMoreMovies,
      onMovieTap: (movie) {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MovieDetailsScreen(
              movieId: movie.id,
              repository: repository,
            ),
          ),
        );
      },
    );
  }
}

class _PaginatedMoviesGrid extends StatefulWidget {
  final List<MovieModel> movies;
  final bool isLoadingMore;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<MovieModel> onMovieTap;

  const _PaginatedMoviesGrid({
    required this.movies,
    required this.isLoadingMore,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onMovieTap,
  });

  @override
  State<_PaginatedMoviesGrid> createState() => _PaginatedMoviesGridState();
}

class _PaginatedMoviesGridState extends State<_PaginatedMoviesGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.yellow,
      backgroundColor: AppColors.grey,
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final movie = widget.movies[index];
                  return MoviePosterCard(
                    movie: movie,
                    borderRadius: 16,
                    showInfoOverlay: true,
                    onTap: () => widget.onMovieTap(movie),
                  );
                },
                childCount: widget.movies.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.67,
              ),
            ),
          ),
          if (widget.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.yellow),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
