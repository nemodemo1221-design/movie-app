import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/models/movie_details_model.dart';
import 'package:movie_app/screens/movie_details/widgets/cast_card.dart';

/// Displays the movie cast list with actor thumbnails, names, and characters.
class MovieCastSection extends StatelessWidget {
  final List<CastMember> cast;

  const MovieCastSection({
    super.key,
    required this.cast,
  });

  @override
  Widget build(BuildContext context) {
    if (cast.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cast',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < cast.length; i++) ...[
          CastCard(member: cast[i]),
          if (i < cast.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}
