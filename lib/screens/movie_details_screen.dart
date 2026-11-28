import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/widgets/movie_poster_card.dart';
import 'package:movie_app/cubits/movie_details_cubit.dart';
import 'package:movie_app/cubits/movie_details_state.dart';
import 'package:movie_app/models/movie_details_model.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/widgets/browse_status_views.dart';
import 'package:movie_app/screens/widgets/details/movie_cast_section.dart';
import 'package:movie_app/screens/widgets/details/movie_genres_section.dart';
import 'package:movie_app/screens/widgets/details/movie_hero_section.dart';
import 'package:movie_app/screens/widgets/details/movie_screenshots_section.dart';
import 'package:movie_app/screens/widgets/details/movie_stats_row.dart';

class MovieDetailsScreen extends StatelessWidget {
  static const String routeName = '/movie-details';

  final int movieId;
  final MovieRepository? repository;

  const MovieDetailsScreen({
    super.key,
    required this.movieId,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          MovieDetailsCubit(repository: repository)..fetchMovieDetails(movieId),
      child: Scaffold(
        backgroundColor: AppColors.darkBlack,
        body: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
          builder: (context, state) {
            return switch (state) {
              MovieDetailsInitial() ||
              MovieDetailsLoading() =>
                _buildStatusScaffold(
                  context,
                  const BrowseLoadingView(),
                ),
              MovieDetailsError(:final message) => _buildStatusScaffold(
                  context,
                  BrowseErrorView(
                    message: message,
                    onRetry: () => context
                        .read<MovieDetailsCubit>()
                        .fetchMovieDetails(movieId),
                  ),
                ),
              MovieDetailsLoaded(:final details, :final isBookmarked) =>
                _MovieDetailsContent(
                  details: details,
                  isBookmarked: isBookmarked,
                  repository: repository,
                ),
            };
          },
        ),
      ),
    );
  }

  Widget _buildStatusScaffold(BuildContext context, Widget child) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MovieDetailsContent extends StatelessWidget {
  final MovieDetailsModel details;
  final bool isBookmarked;
  final MovieRepository? repository;

  const _MovieDetailsContent({
    required this.details,
    required this.isBookmarked,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final movie = details.movie;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MovieHeroSection(
            details: details,
            isBookmarked: isBookmarked,
            onBack: () => Navigator.of(context).maybePop(),
            onToggleBookmark: () =>
                context.read<MovieDetailsCubit>().toggleBookmark(),
            onPlayTap: () => _showWatchNotice(context, movie.title),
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
                  onWatchPressed: () => _showWatchNotice(context, movie.title),
                ),
                if (details.screenshots.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  MovieScreenshotsSection(screenshots: details.screenshots),
                ],
                if (details.similarMovies.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _SimilarMoviesSection(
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
                  _SummarySection(summary: movie.summary),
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

  void _showWatchNotice(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Watch "$title"'),
        backgroundColor: AppColors.grey,
      ),
    );
  }
}

class _SimilarMoviesSection extends StatelessWidget {
  final List<MovieModel> movies;
  final ValueChanged<MovieModel> onMovieTap;

  const _SimilarMoviesSection({
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Similar',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: movies.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.67,
          ),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return MoviePosterCard(
              movie: movie,
              borderRadius: 16,
              showInfoOverlay: false,
              onTap: () => onMovieTap(movie),
            );
          },
        ),
      ],
    );
  }
}

class _SummarySection extends StatelessWidget {
  final String summary;

  const _SummarySection({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Summary',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          summary,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.9),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
