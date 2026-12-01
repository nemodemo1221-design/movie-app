import 'package:flutter/material.dart';
import 'package:movie_app/assets_manager.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/widgets/movie_network_image.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';

import 'featured_carousel.dart';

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
            const _BannerImage(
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
            const _BannerImage(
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

class HeroBackdrop extends StatelessWidget {
  final String imageUrl;

  const HeroBackdrop({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: imageUrl.isEmpty
              ? const ColoredBox(
                  key: ValueKey<String>('empty-backdrop'),
                  color: AppColors.darkBlack,
                )
              : Opacity(
                  key: ValueKey<String>(imageUrl),
                  opacity: 0.78,
                  child: MovieNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x26121312),
                Color(0x4D121312),
                Color(0xB3121312),
                Color(0xEE121312),
                AppColors.darkBlack,
              ],
              stops: [0.0, 0.35, 0.70, 0.90, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _BannerImage extends StatelessWidget {
  final String assetPath;
  final String semanticLabel;
  final double width;
  final double height;

  const _BannerImage({
    required this.assetPath,
    required this.semanticLabel,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
