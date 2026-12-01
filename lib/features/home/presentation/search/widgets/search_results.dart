import 'package:flutter/material.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/search/widgets/search_message.dart';
import 'package:movie_app/features/home/presentation/search/widgets/search_poster_grid.dart';
import 'package:movie_app/network/resources.dart';

class SearchResults extends StatelessWidget {
  final Resources<List<MovieEntity>> resource;
  final VoidCallback onRetry;
  final ValueChanged<MovieEntity> onMovieTap;

  const SearchResults({
    super.key,
    required this.resource,
    required this.onRetry,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return switch (resource.status) {
      Status.initial => const SearchMessage(
          icon: Icons.movie_filter_outlined,
          message: 'Search for a movie',
        ),
      Status.loading => const SearchPosterGrid.loading(),
      Status.success => (resource.data ?? const <MovieEntity>[]).isEmpty
          ? const SearchMessage(
              icon: Icons.search_off_rounded,
              message: 'No movies found',
            )
          : SearchPosterGrid(movies: resource.data!, onMovieTap: onMovieTap),
      Status.error => SearchMessage(
          icon: Icons.wifi_off_rounded,
          message: resource.message ?? 'Could not load movies',
          onRetry: onRetry,
        ),
    };
  }
}
