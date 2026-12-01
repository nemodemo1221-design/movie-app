import 'package:flutter/material.dart';
import 'package:movie_app/colors/app_colors.dart';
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
            const _CarouselShimmerRow(),
            const SizedBox(height: 22),
            _box(width: 210, height: 42, radius: 12),
            const SizedBox(height: 24),
            const _GenreHeaderShimmer(),
            const SizedBox(height: 14),
            const _GenreCardsShimmerRow(),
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

class _CarouselShimmerRow extends StatelessWidget {
  const _CarouselShimmerRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 356,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: HomeShimmer._box(width: 72, height: 286, radius: 16)),
          const SizedBox(width: 12),
          HomeShimmer._box(width: 236, height: 350, radius: 20),
          const SizedBox(width: 12),
          Flexible(child: HomeShimmer._box(width: 72, height: 286, radius: 16)),
        ],
      ),
    );
  }
}

class _GenreHeaderShimmer extends StatelessWidget {
  const _GenreHeaderShimmer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          HomeShimmer._box(width: 84, height: 22, radius: 8),
          HomeShimmer._box(width: 78, height: 18, radius: 8),
        ],
      ),
    );
  }
}

class _GenreCardsShimmerRow extends StatelessWidget {
  const _GenreCardsShimmerRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, _) =>
            HomeShimmer._box(width: 146, height: 220, radius: 16),
      ),
    );
  }
}
