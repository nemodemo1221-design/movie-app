import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/constants/assets_manager.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/models/onboarding_model.dart';
import 'package:movie_app/screens/onboarding/widgets/onboarding_page_item.dart';

class OnBoarddingScreen extends StatefulWidget {
  static const String routeName = '/onboarding';

  const OnBoarddingScreen({super.key});

  @override
  State<OnBoarddingScreen> createState() => _OnBoarddingScreenState();
}

class _OnBoarddingScreenState extends State<OnBoarddingScreen> {
  static const List<OnboardingModel> _steps = [
    OnboardingModel(
      image: AssetsManager.onboardingBackground,
      title: 'Find Your Next\nFavorite Movie Here',
      description:
          'Get access to a huge library of movies to suit all tastes. You will surely like it.',
      action: 'Explore Now',
      isFirst: true,
    ),
    OnboardingModel(
      image: AssetsManager.onboardingBackground2,
      title: 'Discover Movies',
      description:
          'Explore a vast collection of movies in all qualities and genres. Find your next favorite film with ease.',
      action: 'Next',
      sheetHeightFactor: 0.24,
      imageTint: AppColors.onboardingTeal,
    ),
    OnboardingModel(
      image: AssetsManager.onboardingBackground3,
      title: 'Explore All Genres',
      description:
          'Discover movies from every genre, in all available qualities. Find something new and exciting to watch every day.',
      action: 'Next',
      showBack: true,
      sheetHeightFactor: 0.22,
      imageTint: AppColors.onboardingAmber,
    ),
    OnboardingModel(
      image: AssetsManager.onboardingBackground4,
      title: 'Create Watchlists',
      description:
          'Save movies to your watchlist to keep track of what you want to watch next. Enjoy films in various qualities and genres.',
      action: 'Next',
      showBack: true,
      sheetHeightFactor: 0.24,
      imageTint: AppColors.onboardingPurple,
    ),
    OnboardingModel(
      image: AssetsManager.onboardingBackground5,
      title: 'Rate, Review, and Learn',
      description:
          "Share your thoughts on the movies you've watched. Dive deep into film details and help others discover great movies with your reviews.",
      action: 'Next',
      showBack: true,
      sheetHeightFactor: 0.28,
      imageTint: AppColors.onboardingWine,
    ),
    OnboardingModel(
      image: AssetsManager.onboardingBackground6,
      title: 'Start Watching Now',
      action: 'Finish',
      showBack: true,
      sheetHeightFactor: 0.19,
      imageTint: AppColors.onboardingSlate,
    ),
  ];

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage == _steps.length - 1) {
      Navigator.pushReplacementNamed(context, RoutesManager.login);
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _back() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: PageView.builder(
            controller: _pageController,
            itemCount: _steps.length,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemBuilder: (context, index) => OnboardingPageItem(
              step: _steps[index],
              onNext: _next,
              onBack: _back,
            ),
          ),
        ),
      ),
    );
  }
}
