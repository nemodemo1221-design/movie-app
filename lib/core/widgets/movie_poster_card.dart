import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/widgets/poster_fallback.dart';
import 'package:movie_app/core/widgets/rating_badge.dart';
import 'package:movie_app/models/movie_model.dart';

/// Displays a movie poster card with a top-left rating badge and optional info overlay.
class MoviePosterCard extends StatelessWidget {
  final MovieModel movie;
  final double borderRadius;
  final bool showInfoOverlay;
  final VoidCallback? onTap;

  const MoviePosterCard({
    super.key,
    required this.movie,
    this.borderRadius = 16,
    this.showInfoOverlay = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.grey,
      borderRadius: BorderRadius.circular(borderRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildPoster(),
            if (showInfoOverlay) _buildBottomInfoOverlay(),
            Positioned(
              top: 8,
              left: 8,
              child: RatingBadge(rating: movie.rating),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPoster() {
    if (movie.posterUrl.isEmpty) {
      if (movie.localPosterAsset.isNotEmpty) {
        return Image.asset(
          movie.localPosterAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return PosterFallback(title: movie.title);
          },
        );
      }
      return PosterFallback(title: movie.title);
    }

    return Image.network(
      movie.posterUrl,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: AppColors.grey,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.yellow,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return PosterFallback(title: movie.title);
      },
    );
  }

  Widget _buildBottomInfoOverlay() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 28, 10, 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              AppColors.black.withValues(alpha: 0.72),
              AppColors.black.withValues(alpha: 0.92),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (movie.year > 0 || movie.genres.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                _buildSubtitle(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.white.withValues(alpha: 0.75),
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _buildSubtitle() {
    final parts = <String>[
      if (movie.year > 0) '${movie.year}',
      if (movie.genres.isNotEmpty) movie.genres.take(2).join(' • '),
    ];
    return parts.join(' | ');
  }
}
