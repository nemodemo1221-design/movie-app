import 'package:flutter/material.dart';

class OnboardingModel {
  final String image;
  final String title;
  final String description;
  final String action;
  final bool showBack;
  final bool isFirst;
  final double? sheetHeightFactor;
  final Color imageTint;

  const OnboardingModel({
    required this.image,
    required this.title,
    this.description = '',
    required this.action,
    this.showBack = false,
    this.isFirst = false,
    this.sheetHeightFactor,
    this.imageTint = Colors.black,
  });
}
