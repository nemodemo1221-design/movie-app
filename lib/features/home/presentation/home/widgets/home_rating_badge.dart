import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class HomeRatingBadge extends StatelessWidget {
  final double rating;

  const HomeRatingBadge({
    super.key,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
      decoration: BoxDecoration(
        color: const Color(0xBD121312),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            rating.toStringAsFixed(1),
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.star_rounded, color: AppColors.yellow, size: 16),
        ],
      ),
    );
  }
}
