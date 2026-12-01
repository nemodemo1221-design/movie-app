import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/genre_movies_section.dart';
import 'package:movie_app/features/home/presentation/home/widgets/hero_backdrop.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_hero_section.dart';

class HomeFeedScroll extends StatelessWidget {
  final List<MovieEntity> featuredMovies;
  final List<MovieEntity> genreMovies;
  final String genreTitle;
  final bool isGenreLoading;
  final int selectedIndex;
  final Future<void> Function() onRefresh;
  final ValueChanged<int> onSelectFeatured;
  final ValueChanged<MovieEntity> onMovieTap;
  final VoidCallback onSeeMore;

  const HomeFeedScroll({
    super.key,
    required this.featuredMovies,
    required this.genreMovies,
    required this.genreTitle,
    required this.isGenreLoading,
    required this.selectedIndex,
    required this.onRefresh,
    required this.onSelectFeatured,
    required this.onMovieTap,
    required this.onSeeMore,
  });

  String get _activeBackdropUrl {
    if (featuredMovies.isEmpty) return '';
    final clamped = selectedIndex.clamp(0, featuredMovies.length - 1);
    final movie = featuredMovies[clamped];
    return movie.posterUrl.isNotEmpty ? movie.posterUrl : movie.backgroundUrl;
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.yellow,
      backgroundColor: AppColors.grey,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Positioned.fill(
                  bottom: 224,
                  child: HeroBackdrop(imageUrl: _activeBackdropUrl),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeHeroSection(
                      featuredMovies: featuredMovies,
                      selectedIndex: selectedIndex,
                      onMovieSelected: onSelectFeatured,
                      onMovieTap: onMovieTap,
                    ),
                    GenreMoviesSection(
                      title: genreTitle,
                      movies: genreMovies,
                      isLoading: isGenreLoading,
                      onSeeMoreTap: onSeeMore,
                      onMovieTap: onMovieTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
    );
  }
}
