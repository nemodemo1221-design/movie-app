import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/features/home/data/datasource/remote/home_remote_data_source.dart';
import 'package:movie_app/features/home/data/mapper/home_mapper.dart';
import 'package:movie_app/features/home/data/repository/home_repository_impl.dart';
import 'package:movie_app/features/home/domain/repository/home_repository.dart';
import 'package:movie_app/features/home/domain/use_case/get_home_movies_usecase.dart';
import 'package:movie_app/features/home/domain/use_case/get_movies_by_genre_usecase.dart';
import 'package:movie_app/features/home/domain/use_case/search_movies_usecase.dart';
import 'package:movie_app/features/home/presentation/home/view/home_cubit.dart';
import 'package:movie_app/features/home/presentation/search/view/search_cubit.dart';
import 'package:movie_app/network/dio_module.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  if (!getIt.isRegistered<Toaster>()) {
    getIt.registerLazySingleton<Toaster>(Toaster.new);
  }
  if (!getIt.isRegistered<Dio>()) {
    getIt.registerLazySingleton<Dio>(DioModule.createClient);
  }
  _registerHomeFeature();
  _registerSearchFeature();
}

void _registerHomeFeature() {
  if (!getIt.isRegistered<HomeMapper>()) {
    getIt.registerLazySingleton<HomeMapper>(HomeMapper.new);
  }
  if (!getIt.isRegistered<HomeRemoteDataSource>()) {
    getIt.registerLazySingleton<HomeRemoteDataSource>(
      () => HomeRemoteDataSourceImpl(getIt<Dio>()),
    );
  }
  if (!getIt.isRegistered<HomeRepository>()) {
    getIt.registerLazySingleton<HomeRepository>(
      () => HomeRepositoryImpl(
        getIt<HomeRemoteDataSource>(),
        getIt<HomeMapper>(),
      ),
    );
  }
  if (!getIt.isRegistered<GetHomeMoviesUseCase>()) {
    getIt.registerLazySingleton<GetHomeMoviesUseCase>(
      () => GetHomeMoviesUseCase(getIt<HomeRepository>()),
    );
  }
  if (!getIt.isRegistered<GetMoviesByGenreUseCase>()) {
    getIt.registerLazySingleton<GetMoviesByGenreUseCase>(
      () => GetMoviesByGenreUseCase(getIt<HomeRepository>()),
    );
  }
  if (!getIt.isRegistered<SearchMoviesUseCase>()) {
    getIt.registerLazySingleton<SearchMoviesUseCase>(
      () => SearchMoviesUseCase(getIt<HomeRepository>()),
    );
  }
  if (!getIt.isRegistered<HomeCubit>()) {
    getIt.registerFactory<HomeCubit>(
      () => HomeCubit(
        getIt<GetHomeMoviesUseCase>(),
        getIt<GetMoviesByGenreUseCase>(),
      ),
    );
  }
}

void _registerSearchFeature() {
  if (!getIt.isRegistered<SearchCubit>()) {
    getIt.registerFactory<SearchCubit>(
      () => SearchCubit(getIt<SearchMoviesUseCase>()),
    );
  }
}
