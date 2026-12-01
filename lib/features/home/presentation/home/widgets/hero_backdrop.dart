import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/widgets/movie_network_image.dart';

class HeroBackdrop extends StatelessWidget {
  final String imageUrl;

  const HeroBackdrop({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: imageUrl.isEmpty
              ? const ColoredBox(
                  key: ValueKey<String>('empty-backdrop'),
                  color: AppColors.darkBlack,
                )
              : Opacity(
                  key: ValueKey<String>(imageUrl),
                  opacity: 0.78,
                  child: MovieNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0x26121312),
                Color(0x4D121312),
                Color(0xB3121312),
                Color(0xEE121312),
                AppColors.darkBlack,
              ],
              stops: [0.0, 0.35, 0.70, 0.90, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}
