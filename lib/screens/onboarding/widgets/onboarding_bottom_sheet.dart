import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/models/onboarding_model.dart';
import 'package:movie_app/screens/onboarding/widgets/onboarding_button.dart';

class OnboardingBottomSheet extends StatelessWidget {
  final OnboardingModel step;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const OnboardingBottomSheet({
    super.key,
    required this.step,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.black,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              height: 1.25,
            ),
          ),
          if (step.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              step.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.white.withValues(alpha: 0.75),
                fontSize: 12,
                height: 1.25,
              ),
            ),
          ],
          SizedBox(height: step.description.isNotEmpty ? 10 : 14),
          OnboardingButton(
            text: step.action,
            onPressed: onNext,
          ),
          if (step.showBack) ...[
            const SizedBox(height: 6),
            OnboardingButton(
              text: 'Back',
              onPressed: onBack,
              isOutlined: true,
            ),
          ],
        ],
      ),
    );
  }
}
