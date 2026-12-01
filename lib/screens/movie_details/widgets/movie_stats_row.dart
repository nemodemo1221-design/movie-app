import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/screens/movie_details/widgets/stat_pill.dart';

/// Displays the red Watch CTA button and metric pills for available movie stats.
class MovieStatsRow extends StatelessWidget {
  final int? likeCount;
  final int runtime;
  final double rating;
  final VoidCallback onWatchPressed;

  const MovieStatsRow({
    super.key,
    this.likeCount,
    required this.runtime,
    required this.rating,
    required this.onWatchPressed,
  });

  @override
  Widget build(BuildContext context) {
    final pills = <Widget>[
      if (likeCount != null)
        Expanded(
          child: StatPill(
            icon: Icons.favorite,
            value: '$likeCount',
          ),
        ),
      if (runtime > 0)
        Expanded(
          child: StatPill(
            icon: Icons.watch_later,
            value: '$runtime',
          ),
        ),
      if (rating > 0)
        Expanded(
          child: StatPill(
            icon: Icons.star_rounded,
            value: rating.toStringAsFixed(1),
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: ElevatedButton(
            onPressed: onWatchPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: AppColors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              'Watch',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        if (pills.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < pills.length; i++) ...[
                pills[i],
                if (i < pills.length - 1) const SizedBox(width: 12),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
