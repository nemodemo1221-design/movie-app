import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class EmptyGenreState extends StatelessWidget {
  const EmptyGenreState({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No movies available right now.',
        style: TextStyle(color: AppColors.white, fontSize: 14),
      ),
    );
  }
}
