import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:movie_app/Profile/profile_screen.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/screens/forget_password_screen.dart';
import 'package:movie_app/screens/login_screen.dart';
import 'package:movie_app/screens/profile_screen.dart' as user_profile;
import 'package:movie_app/screens/register_screen.dart';
import 'routes_manager.dart';
import 'screens/browse_screen.dart';


void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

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
    Future.delayed(const Duration(seconds: 3), () {
      FlutterNativeSplash.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Movie App',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.black,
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
      initialRoute: BrowseScreen.routeName,
      routes: {
        ...RoutesManager.routes,
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        ForgetPasswordScreen.routeName: (_) => const ForgetPasswordScreen(),
        BrowseScreen.routeName: (_) => const BrowseScreen(),
        user_profile.ProfileScreen.routeName: (_) =>
            const user_profile.ProfileScreen(),
        "profile": (_) => const ProfileScreen(),
      },
    );
  }
}
