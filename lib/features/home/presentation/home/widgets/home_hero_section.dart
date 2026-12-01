import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/banner_image.dart';
import 'package:movie_app/features/home/presentation/home/widgets/featured_carousel.dart';

class HomeHeroSection extends StatelessWidget {
  final List<MovieEntity> featuredMovies;
  final int selectedIndex;
  final ValueChanged<int> onMovieSelected;
  final ValueChanged<MovieEntity> onMovieTap;

  const HomeHeroSection({
    super.key,
    required this.featuredMovies,
    required this.selectedIndex,
    required this.onMovieSelected,
    required this.onMovieTap,
  });

  MovieEntity? get _activeMovie {
    if (featuredMovies.isEmpty) return null;
    final clamped = selectedIndex.clamp(0, featuredMovies.length - 1);
    return featuredMovies[clamped];
  }

  @override
  Widget build(BuildContext context) {
    final activeMovie = _activeMovie;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: activeMovie == null ? null : () => onMovieTap(activeMovie),
      child: SafeArea(
        bottom: false,
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            const BannerImage(
              assetPath: AssetsManager.availableNow,
              semanticLabel: 'Available Now',
              width: 260,
              height: 76,
            ),
            const SizedBox(height: 12),
            FeaturedCarousel(
              movies: featuredMovies,
              initialIndex: selectedIndex,
              onPageChanged: onMovieSelected,
              onMovieTap: onMovieTap,
            ),
            const SizedBox(height: 14),
            const BannerImage(
              assetPath: AssetsManager.watchNow,
              semanticLabel: 'Watch Now',
              width: 320,
              height: 112,
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
