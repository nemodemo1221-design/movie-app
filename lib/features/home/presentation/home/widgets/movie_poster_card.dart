import 'package:flutter/material.dart';
import 'package:movie_app/core/widgets/movie_network_image.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_rating_badge.dart';

class MoviePosterCard extends StatelessWidget {
  final MovieEntity movie;
  final double width;
  final double height;
  final double borderRadius;
  final VoidCallback? onTap;

  const MoviePosterCard({
    super.key,
    required this.movie,
    this.width = 140,
    this.height = 210,
    this.borderRadius = 16,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return Semantics(
      button: true,
      label: '${movie.title}, rating ${movie.rating.toStringAsFixed(1)}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MovieNetworkImage(
                  imageUrl: movie.posterUrl,
                  width: width,
                  height: height,
                  borderRadius: radius,
                ),
                PositionedDirectional(
                  top: 10,
                  start: 10,
                  child: HomeRatingBadge(rating: movie.rating),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
