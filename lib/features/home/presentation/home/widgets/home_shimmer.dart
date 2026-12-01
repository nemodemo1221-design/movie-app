import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/features/home/presentation/home/widgets/carousel_shimmer_row.dart';
import 'package:movie_app/features/home/presentation/home/widgets/genre_cards_shimmer_row.dart';
import 'package:movie_app/features/home/presentation/home/widgets/genre_header_shimmer.dart';
import 'package:shimmer/shimmer.dart';

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.grey,
      highlightColor: const Color(0xFF3E413E),
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 20),
            _box(width: 180, height: 34, radius: 10),
            const SizedBox(height: 18),
            const CarouselShimmerRow(),
            const SizedBox(height: 22),
            _box(width: 210, height: 42, radius: 12),
            const SizedBox(height: 24),
            const GenreHeaderShimmer(),
            const SizedBox(height: 14),
            const GenreCardsShimmerRow(),
          ],
        ),
      ),
    );
  }

  static Widget _box({
    required double width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.grey,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
