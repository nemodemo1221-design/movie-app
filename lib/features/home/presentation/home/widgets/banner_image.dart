import 'package:flutter/material.dart';

class BannerImage extends StatelessWidget {
  final String assetPath;
  final String semanticLabel;
  final double width;
  final double height;

  const BannerImage({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Image.asset(
        assetPath,
        width: width,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
