import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:shimmer/shimmer.dart';

class MovieNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const MovieNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final content = imageUrl.isEmpty
        ? _buildFallback()
        : CachedNetworkImage(
            imageUrl: imageUrl,
            width: width,
            height: height,
            fit: fit,
            placeholder: (_, _) => _buildShimmerPlaceholder(),
            errorWidget: (_, _, _) => _buildFallback(),
          );
    if (borderRadius == null) return content;
    return ClipRRect(borderRadius: borderRadius!, child: content);
  }

  Widget _buildShimmerPlaceholder() {
    return Shimmer.fromColors(
      baseColor: AppColors.grey,
      highlightColor: const Color(0xFF3A3D3A),
      child: Container(width: width, height: height, color: AppColors.grey),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.grey,
      alignment: AlignmentDirectional.center,
      child: const Icon(Icons.movie_outlined, color: AppColors.white, size: 28),
    );
  }
}
