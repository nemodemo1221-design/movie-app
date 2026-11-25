import 'package:flutter/material.dart';

import 'ui/home/screens/home_screen.dart';
import 'ui/onboarding/screens/on_boardding_screen.dart';

class RoutesManager {
  RoutesManager._();

  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String home = '/home';

  static const String initialRoute = onboarding;

  static final Map<String, WidgetBuilder> routes = {
    onboarding: (_) => const OnBoarddingScreen(),
    login: (_) => const _PlaceholderPage(title: 'Login'),
    home: (_) => const HomeScreen(),
  };
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title screen')),
    );
  }
}
