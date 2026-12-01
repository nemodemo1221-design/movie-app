import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class SearchHeading extends StatelessWidget {
  const SearchHeading({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 5, 14, 14),
      child: Text(
        'Search',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: AppColors.white.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}
