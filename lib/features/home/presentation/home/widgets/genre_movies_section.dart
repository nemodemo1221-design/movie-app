import 'package:flutter/material.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:shimmer/shimmer.dart';

import 'movie_poster_card.dart';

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
        _SectionHeader(title: title, onSeeMoreTap: onSeeMoreTap),
        const SizedBox(height: 8),
        SizedBox(height: 224, child: _buildListBody()),
      ],
    );
  }

  Widget _buildListBody() {
    if (isLoading) {
      return const _GenreShimmerRow();
    }
    if (movies.isEmpty) {
      return const _EmptyGenreState();
    }
    return _GenrePosterList(movies: movies, onMovieTap: onMovieTap);
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeMoreTap;

  const _SectionHeader({required this.title, required this.onSeeMoreTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: InkWell(
              onTap: onSeeMoreTap,
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: 6,
                  vertical: 8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'See More',
                      style: TextStyle(
                        color: AppColors.yellow,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward,
                      color: AppColors.yellow,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GenrePosterList extends StatelessWidget {
  final List<MovieEntity> movies;
  final ValueChanged<MovieEntity> onMovieTap;

  const _GenrePosterList({required this.movies, required this.onMovieTap});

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

class _GenreShimmerRow extends StatelessWidget {
  const _GenreShimmerRow();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.grey,
      highlightColor: const Color(0xFF3E413E),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) => Container(
          width: 146,
          height: 220,
          decoration: BoxDecoration(
            color: AppColors.grey,
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _EmptyGenreState extends StatelessWidget {
  const _EmptyGenreState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No movies available right now.',
        style: TextStyle(color: AppColors.white, fontSize: 14),
      ),
    );
  }
}
