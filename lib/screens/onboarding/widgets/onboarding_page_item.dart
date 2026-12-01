import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/models/onboarding_model.dart';
import 'package:movie_app/screens/onboarding/widgets/onboarding_bottom_sheet.dart';
import 'package:movie_app/screens/onboarding/widgets/onboarding_button.dart';

class OnboardingPageItem extends StatelessWidget {
  final OnboardingModel step;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const OnboardingPageItem({
    super.key,
    required this.step,
    required this.onNext,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    if (step.isFirst) {
      return _buildFirstPage();
    }
    return _buildStandardPage();
  }

  Widget _buildFirstPage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset(
            step.image,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            filterQuality: FilterQuality.high,
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.5),
                  AppColors.black,
                ],
                stops: const [0.4, 0.7, 0.96],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    step.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    step.description,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.white.withValues(alpha: 0.75),
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 24),
                  OnboardingButton(
                    text: step.action,
                    onPressed: onNext,
                    height: 52,
                    fontSize: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStandardPage() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalHeight = constraints.maxHeight;
        final sheetHeight = (totalHeight * (step.sheetHeightFactor ?? 0.32))
            .clamp(180.0, 320.0)
            .toDouble();

        // Image covers from top down to just below the sheet edge
        final imageHeight = totalHeight - sheetHeight + 40;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Image positioned from top, not full screen — matches Figma
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    step.image,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    filterQuality: FilterQuality.high,
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            step.imageTint.withValues(alpha: 0.78),
                            AppColors.black,
                          ],
                          stops: const [0.0, 0.42, 0.82, 1.0],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
                height: sheetHeight,
                child: OnboardingBottomSheet(
                  step: step,
                  onNext: onNext,
                  onBack: onBack,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
