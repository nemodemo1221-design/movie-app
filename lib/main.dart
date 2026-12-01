import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/routes/routes_manager.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/firebase/firebase_auth_service.dart';
import 'package:movie_app/firebase/firebase_initializer.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await FirebaseInitializer.initialize();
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
    configureDependencies();
    Future.delayed(const Duration(seconds: 3), () {
      FlutterNativeSplash.remove();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isSignedIn = FirebaseAuthService().isSignedIn;

    return AppCubits.initialize(
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Movie App',
        scaffoldMessengerKey: getIt<Toaster>().messengerKey,
        navigatorObservers: [appRouteObserver],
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
        initialRoute:
            isSignedIn ? RoutesManager.home : RoutesManager.initialRoute,
        routes: RoutesManager.routes,
        onGenerateRoute: RoutesManager.onGenerateRoute,
      ),
    );
  }
}
