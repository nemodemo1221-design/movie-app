import 'package:flutter/material.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/movie_poster_card.dart';

class GenrePosterList extends StatelessWidget {
  final List<MovieEntity> movies;
  final ValueChanged<MovieEntity> onMovieTap;

  const GenrePosterList({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      itemCount: movies.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MoviePosterCard(
          key: ValueKey<int>(movie.id),
          movie: movie,
          width: 146,
          height: 220,
          borderRadius: 16,
          onTap: () => onMovieTap(movie),
        );
      },
    );
  }
}
