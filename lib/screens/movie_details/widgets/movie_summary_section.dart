import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class MovieSummarySection extends StatelessWidget {
  final String summary;

  const MovieSummarySection({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Summary',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          summary,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.9),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}
