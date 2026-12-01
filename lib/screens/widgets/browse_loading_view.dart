import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

/// Loading indicator shown while movies are being fetched.
class BrowseLoadingView extends StatelessWidget {
  const BrowseLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(color: AppColors.yellow),
    );
  }
}
