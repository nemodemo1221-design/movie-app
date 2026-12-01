import 'package:flutter/material.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/empty_genre_state.dart';
import 'package:movie_app/features/home/presentation/home/widgets/genre_poster_list.dart';
import 'package:movie_app/features/home/presentation/home/widgets/genre_shimmer_row.dart';
import 'package:movie_app/features/home/presentation/home/widgets/section_header.dart';

class GenreMoviesSection extends StatelessWidget {
  final String title;
  final List<MovieEntity> movies;
  final bool isLoading;
  final VoidCallback onSeeMoreTap;
  final ValueChanged<MovieEntity> onMovieTap;

  const GenreMoviesSection({
    super.key,
    required this.title,
    required this.movies,
    this.isLoading = false,
    required this.onSeeMoreTap,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, onSeeMoreTap: onSeeMoreTap),
        const SizedBox(height: 8),
        SizedBox(height: 224, child: _buildListBody()),
      ],
    );
  }

  Widget _buildListBody() {
    if (isLoading) {
      return const GenreShimmerRow();
    }
    if (movies.isEmpty) {
      return const EmptyGenreState();
    }
    return GenrePosterList(movies: movies, onMovieTap: onMovieTap);
  }
}
