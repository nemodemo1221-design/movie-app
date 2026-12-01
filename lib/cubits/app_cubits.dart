import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/firebase/firebase_auth_service.dart';
import 'package:movie_app/firebase/firebase_user_service.dart';
import 'package:movie_app/repositories/history_repository.dart';

/// Centralizes Cubit creation and app-wide BlocProvider initialization.
class AppCubits {
  const AppCubits._();

  static Widget initialize({
    required Widget child,
    FirebaseAuthService? authService,
    FirebaseUserService? userService,
    HistoryRepository? historyRepository,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProfileCubit>(
          create: (_) => ProfileCubit(
            authService: authService,
            userService: userService,
            historyRepository: historyRepository,
          ),
        ),
      ],
      child: child,
    );
  }

  /// Safely reads [ProfileCubit] from [context] when a provider is mounted.
  static ProfileCubit? maybeProfile(BuildContext context) {
    try {
      return context.read<ProfileCubit>();
    } catch (_) {
      return null;
    }
  }
}
