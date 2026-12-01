import 'package:flutter/material.dart';
import 'package:movie_app/navigation/main_screen.dart';
import 'package:movie_app/screens/auth/forget_password_screen.dart';
import 'package:movie_app/screens/auth/login_screen.dart';
import 'package:movie_app/screens/auth/register_screen.dart';
import 'package:movie_app/screens/browse/browse_screen.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';
import 'package:movie_app/screens/onboarding/onboarding_screen.dart';
import 'package:movie_app/screens/profile/profile_screen.dart';
import 'package:movie_app/screens/profile/update_profile_screen.dart';

final RouteObserver<ModalRoute<void>> appRouteObserver =
    RouteObserver<ModalRoute<void>>();

class RoutesManager {
  RoutesManager._();

  static const String onboarding = OnBoarddingScreen.routeName;
  static const String login = LoginScreen.routeName;
  static const String register = RegisterScreen.routeName;
  static const String forgetPassword = ForgetPasswordScreen.routeName;
  static const String home = MainScreen.routeName;
  static const String browse = BrowseScreen.routeName;
  static const String profile = ProfileScreen.routeName;
  static const String updateProfile = UpdateProfileScreen.routeName;
  static const String movieDetails = MovieDetailsScreen.routeName;

  static const String initialRoute = onboarding;

  static final Map<String, WidgetBuilder> routes = {
    onboarding: (_) => const OnBoarddingScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    forgetPassword: (_) => const ForgetPasswordScreen(),
    browse: (_) => const BrowseScreen(),
    profile: (_) => const ProfileScreen(),
    updateProfile: (_) => const UpdateProfileScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        final initialIndex = settings.arguments is int
            ? settings.arguments as int
            : 0;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MainScreen(initialIndex: initialIndex),
        );
      case movieDetails:
        final movieId = settings.arguments is int
            ? settings.arguments as int
            : null;
        if (movieId == null) return null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => MovieDetailsScreen(movieId: movieId),
        );
      default:
        return null;
    }
  }
}
