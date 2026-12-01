import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/cubits/movie_details_cubit.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/cubits/profile_state.dart';
import 'package:movie_app/models/movie_details_model.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_cast_section.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_genres_section.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_hero_section.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_screenshots_section.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_stats_row.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_summary_section.dart';
import 'package:movie_app/screens/movie_details/widgets/similar_movies_section.dart';

class MovieDetailsContent extends StatelessWidget {
  final MovieDetailsModel details;
  final bool isBookmarked;
  final MovieRepository? repository;

  const MovieDetailsContent({
    super.key,
    required this.details,
    required this.isBookmarked,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final movie = details.movie;
    final profileCubit = AppCubits.maybeProfile(context);

    if (profileCubit != null) {
      return BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, profileState) {
          final isInWatchlist = profileState.profile.wishList.any(
            (item) => item.id == movie.id,
          );
          return _buildBody(context, isInWatchlist, profileCubit);
        },
      );
    }

    return _buildBody(context, isBookmarked, null);
  }

  Widget _buildBody(
    BuildContext context,
    bool effectiveBookmarked,
    ProfileCubit? profileCubit,
  ) {
    final movie = details.movie;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MovieHeroSection(
            details: details,
            isBookmarked: effectiveBookmarked,
            onBack: () => Navigator.of(context).maybePop(),
            onToggleBookmark: () =>
                _onToggleWatchlist(context, movie, profileCubit),
            onPlayTap: () => _showPlayNotice(context, movie.title),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MovieStatsRow(
                  likeCount: details.likeCount,
                  runtime: movie.runtime,
                  rating: movie.rating,
                  onWatchPressed: () =>
                      _onWatchPressed(context, movie, profileCubit),
                ),
                if (details.screenshots.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  MovieScreenshotsSection(screenshots: details.screenshots),
                ],
                if (details.similarMovies.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SimilarMoviesSection(
                    movies: details.similarMovies.take(4).toList(),
                    onMovieTap: (similar) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MovieDetailsScreen(
                            movieId: similar.id,
                            repository: repository,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                if (movie.summary.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  MovieSummarySection(summary: movie.summary),
                ],
                if (details.cast.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  MovieCastSection(cast: details.cast),
                ],
                if (movie.genres.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  MovieGenresSection(genres: movie.genres),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onToggleWatchlist(
    BuildContext context,
    MovieModel movie,
    ProfileCubit? profileCubit,
  ) {
    context.read<MovieDetailsCubit>().toggleBookmark();
    if (profileCubit == null) return;

    final added = profileCubit.toggleWishList(movie);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? 'Added "${movie.title}" to Watch List'
                : 'Removed "${movie.title}" from Watch List',
          ),
          backgroundColor: AppColors.grey,
        ),
      );
  }

  void _onWatchPressed(
    BuildContext context,
    MovieModel movie,
    ProfileCubit? profileCubit,
  ) {
    profileCubit?.addToHistory(movie);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            profileCubit != null
                ? 'Added "${movie.title}" to History'
                : 'Watch "${movie.title}"',
          ),
          backgroundColor: AppColors.grey,
        ),
      );
  }

  void _showPlayNotice(BuildContext context, String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Playing "$title"'),
          backgroundColor: AppColors.grey,
        ),
      );
  }
}
