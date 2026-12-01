import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';

class Toaster {
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  void showInfo(String message) => _show(message, AppColors.grey);

  void showSuccess(String message) => _show(message, AppColors.green);

  void showError(String message) => _show(message, AppColors.red);

  void _show(String message, Color backgroundColor) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(color: AppColors.white),
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 3500),
        ),
      );
  }
}
