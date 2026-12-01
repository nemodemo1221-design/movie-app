import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/cubits/browse_cubit.dart';
import 'package:movie_app/cubits/browse_state.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/browse/widgets/genre_tab_bar.dart';
import 'package:movie_app/screens/browse/widgets/paginated_movies_grid.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';
import 'package:movie_app/screens/widgets/browse_empty_view.dart';
import 'package:movie_app/screens/widgets/browse_loading_view.dart';

class BrowseContent extends StatelessWidget {
  final BrowseLoaded state;
  final MovieRepository? repository;

  const BrowseContent({
    super.key,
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

    return PaginatedMoviesGrid(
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
