import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/widgets/movie_poster_card.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';

/// Displays Watch List or History movies in a 3-column poster grid.
class HistoryMoviesGrid extends StatelessWidget {
  final List<MovieModel> movies;
  final MovieRepository? repository;
  final ValueChanged<MovieModel>? onMovieTap;

  const HistoryMoviesGrid({
    super.key,
    required this.movies,
    this.repository,
    this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return Center(
        child: Image.asset(
          AssetsManager.emptyImage,
          width: 124,
          height: 124,
          fit: BoxFit.contain,
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: movies.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.67,
      ),
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MoviePosterCard(
          movie: movie,
          borderRadius: 14,
          showInfoOverlay: false,
          onTap: () {
            if (onMovieTap != null) {
              onMovieTap!(movie);
              return;
            }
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
      },
    );
  }
}
