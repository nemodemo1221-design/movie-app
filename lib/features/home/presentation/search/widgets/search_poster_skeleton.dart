import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:shimmer/shimmer.dart';

class SearchPosterSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const SearchPosterSkeleton({
    super.key,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Shimmer.fromColors(
        baseColor: AppColors.grey,
        highlightColor: AppColors.white.withValues(alpha: 0.16),
        child: Container(width: width, height: height, color: AppColors.grey),
      ),
    );
  }
}
