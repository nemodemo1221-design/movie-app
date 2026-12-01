import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:movie_app/Profile/profile_screen.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/screens/forget_password_screen.dart';
import 'package:movie_app/screens/login_screen.dart';
import 'package:movie_app/screens/register_screen.dart';

import 'routes_manager.dart';

void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  configureDependencies();

  runApp(const MyApp());

  WidgetsBinding.instance.addPostFrameCallback((_) {
    FlutterNativeSplash.remove();
  });
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), FlutterNativeSplash.remove);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: getIt<Toaster>().messengerKey,
      navigatorObservers: [appRouteObserver],
      title: 'Movie App',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBlack,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.yellow,
          surface: AppColors.grey,
          error: AppColors.red,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: AppColors.yellow),
        ),
      ),
      initialRoute: RoutesManager.initialRoute,
      routes: {
        ...RoutesManager.routes,
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        ForgetPasswordScreen.routeName: (_) => const ForgetPasswordScreen(),
        'profile': (_) => const ProfileScreen(),
      },
    );
  }
}
