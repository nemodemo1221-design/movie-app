import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/widgets/movie_poster_card.dart';
import 'package:movie_app/models/movie_model.dart';

class SimilarMoviesSection extends StatelessWidget {
  final List<MovieModel> movies;
  final ValueChanged<MovieModel> onMovieTap;

  const SimilarMoviesSection({
    super.key,
    required this.movies,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Similar',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: movies.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.67,
          ),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return MoviePosterCard(
              movie: movie,
              borderRadius: 16,
              showInfoOverlay: false,
              onTap: () => onMovieTap(movie),
            );
          },
        ),
      ],
    );
  }
}
