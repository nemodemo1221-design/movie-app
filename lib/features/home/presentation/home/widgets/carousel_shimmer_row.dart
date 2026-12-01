import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class CarouselShimmerRow extends StatelessWidget {
  const CarouselShimmerRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 356,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Container(
              width: 72,
              height: 286,
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 236,
            height: 350,
            decoration: BoxDecoration(
              color: AppColors.grey,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Container(
              width: 72,
              height: 286,
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
