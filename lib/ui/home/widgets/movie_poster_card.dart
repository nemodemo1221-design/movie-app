import 'package:flutter/material.dart';

import '../../../colors/app_colors.dart';
import '../models/movie.dart';

class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    required this.movie,
    this.width = 112,
    this.height = 164,
    this.showTitle = false,
    super.key,
  });

  final Movie movie;
  final double width;
  final double height;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                SizedBox(
                  width: width,
                  height: height,
                  child: _PosterImage(url: movie.posterUrl),
                ),
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.darkBlack.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          movie.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Icon(
                          Icons.star,
                          color: AppColors.yellow,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (showTitle) ...[
            const SizedBox(height: 7),
            Text(
              movie.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.white, fontSize: 12),
            ),
            Text(
              movie.year == 0 ? 'Movie' : '${movie.year}',
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.55),
                fontSize: 10,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PosterImage extends StatelessWidget {
  const _PosterImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _PosterFallback();
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const _PosterFallback(),
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const _PosterFallback(icon: Icons.movie_outlined),
    );
  }
}

class _PosterFallback extends StatelessWidget {
  const _PosterFallback({this.icon = Icons.local_movies_outlined});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.grey,
      child: Center(child: Icon(icon, color: Colors.white54, size: 34)),
    );
  }
}
