import 'package:flutter/material.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/widgets/movie_network_image.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';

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
                  child: _RatingBadge(rating: movie.rating),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  final double rating;

  const _RatingBadge({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
      decoration: BoxDecoration(
        color: const Color(0xBD121312),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star_rounded, color: AppColors.yellow, size: 16),
        ],
      ),
    );
  }
}
