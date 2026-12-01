import 'package:flutter/material.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/movie_poster_card.dart';

class FeaturedCarousel extends StatefulWidget {
  final List<MovieEntity> movies;
  final int initialIndex;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<MovieEntity> onMovieTap;

  const FeaturedCarousel({
    super.key,
    required this.movies,
    required this.initialIndex,
    required this.onPageChanged,
    required this.onMovieTap,
  });

  @override
  State<FeaturedCarousel> createState() => _FeaturedCarouselState();
}

class _FeaturedCarouselState extends State<FeaturedCarousel> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    final clamped = widget.movies.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, widget.movies.length - 1);
    _pageController = PageController(
      initialPage: clamped,
      viewportFraction: 0.59,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) {
      return const SizedBox(height: 356);
    }
    return SizedBox(
      height: 356,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.movies.length,
        onPageChanged: widget.onPageChanged,
        itemBuilder: _buildCarouselItem,
      ),
    );
  }

  Widget _buildCarouselItem(BuildContext context, int index) {
    final movie = widget.movies[index];
    return AnimatedBuilder(
      key: ValueKey<int>(movie.id),
      animation: _pageController,
      builder: (context, child) =>
          Transform.scale(scale: _computeScale(index), child: child),
      child: Center(
        child: MoviePosterCard(
          movie: movie,
          width: 236,
          height: 350,
          borderRadius: 20,
          onTap: () => widget.onMovieTap(movie),
        ),
      ),
    );
  }

  double _computeScale(int index) {
    if (!_pageController.hasClients ||
        !_pageController.position.haveDimensions) {
      return index == widget.initialIndex ? 1.0 : 0.82;
    }
    final currentPage = _pageController.page ?? widget.initialIndex.toDouble();
    final distance = (currentPage - index).abs().clamp(0.0, 1.0);
    return 1.0 - (distance * 0.18);
  }
}
