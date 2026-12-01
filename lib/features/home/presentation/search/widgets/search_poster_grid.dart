import 'package:flutter/material.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/movie_poster_card.dart';
import 'package:movie_app/features/home/presentation/search/widgets/search_poster_skeleton.dart';

class SearchPosterGrid extends StatelessWidget {
  final List<MovieEntity> movies;
  final ValueChanged<MovieEntity>? onMovieTap;
  final bool isLoading;

  const SearchPosterGrid({
    super.key,
    required this.movies,
    required this.onMovieTap,
  }) : isLoading = false;

  const SearchPosterGrid.loading({super.key})
      : movies = const [],
        onMovieTap = null,
        isLoading = true;

  @override
  Widget build(BuildContext context) {
    final itemCount = isLoading ? 8 : movies.length;
    return GridView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 94),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.69,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => LayoutBuilder(
        builder: (context, constraints) {
          if (isLoading) {
            return SearchPosterSkeleton(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
            );
          }
          final movie = movies[index];
          return MoviePosterCard(
            key: ValueKey(movie.id),
            movie: movie,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            borderRadius: 12,
            onTap: () => onMovieTap?.call(movie),
          );
        },
      ),
    );
  }
}
