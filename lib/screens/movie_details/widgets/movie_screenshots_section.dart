import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

/// Displays movie screenshots stacked vertically.
class MovieScreenshotsSection extends StatelessWidget {
  final List<String> screenshots;

  const MovieScreenshotsSection({
    super.key,
    required this.screenshots,
  });

  @override
  Widget build(BuildContext context) {
    if (screenshots.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Screen Shots',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < screenshots.length; i++) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: double.infinity,
              height: 155,
              child: Image.network(
                screenshots[i],
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return Container(
                    color: AppColors.grey,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.yellow,
                    ),
                  );
                },
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.grey,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ),
          if (i < screenshots.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}
