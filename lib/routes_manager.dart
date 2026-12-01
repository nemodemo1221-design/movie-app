import 'package:flutter/material.dart';
import 'package:movie_app/navigation/main_screen.dart';
import 'package:movie_app/screens/login_screen.dart';
import 'package:movie_app/ui/onboarding/screens/on_boardding_screen.dart';

final RouteObserver<ModalRoute<void>> appRouteObserver =
    RouteObserver<ModalRoute<void>>();

class RoutesManager {
  RoutesManager._();

  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String home = '/home';

  static const String initialRoute = home;

  static final Map<String, WidgetBuilder> routes = {
    onboarding: (_) => const OnBoarddingScreen(),
    login: (_) => const LoginScreen(),
    home: (_) => const MainScreen(),
  };
}
