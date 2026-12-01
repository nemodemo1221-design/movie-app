import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/models/movie_details_model.dart';

/// Top hero poster with back/watchlist actions, play button, title, and year.
class MovieHeroSection extends StatelessWidget {
  final MovieDetailsModel details;
  final bool isBookmarked;
  final VoidCallback onBack;
  final VoidCallback onToggleBookmark;
  final VoidCallback onPlayTap;

  const MovieHeroSection({
    super.key,
    required this.details,
    required this.isBookmarked,
    required this.onBack,
    required this.onToggleBookmark,
    required this.onPlayTap,
  });

  @override
  Widget build(BuildContext context) {
    final movie = details.movie;

    return SizedBox(
      height: 500,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildHeroImage(),
          _buildGradientOverlay(),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.white,
                        size: 24,
                      ),
                    ),
                    IconButton(
                      tooltip: isBookmarked
                          ? 'Remove from Watch List'
                          : 'Add to Watch List',
                      onPressed: onToggleBookmark,
                      icon: Icon(
                        Icons.bookmark_rounded,
                        color: isBookmarked ? AppColors.yellow : AppColors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.08),
            child: GestureDetector(
              onTap: onPlayTap,
              child: Container(
                width: 92,
                height: 92,
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.yellow,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.yellow,
                    border: Border.all(
                      color: AppColors.white,
                      width: 5,
                    ),
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.white,
                    size: 46,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (movie.title.isNotEmpty)
                  Text(
                    movie.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                if (movie.year > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    '${movie.year}',
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.75),
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    final imageUrl = details.heroImageUrl;
    if (imageUrl.isEmpty) {
      return Container(color: AppColors.grey);
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(color: AppColors.grey),
    );
  }

  Widget _buildGradientOverlay() {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.45, 0.82, 1.0],
          colors: [
            AppColors.darkBlack.withValues(alpha: 0.35),
            Colors.transparent,
            AppColors.darkBlack.withValues(alpha: 0.8),
            AppColors.darkBlack,
          ],
        ),
      ),
    );
  }
}
