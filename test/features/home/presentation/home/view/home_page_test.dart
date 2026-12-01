import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/use_case/get_home_movies_usecase.dart';
import 'package:movie_app/features/home/domain/use_case/get_movies_by_genre_usecase.dart';
import 'package:movie_app/features/home/presentation/home/view/home_cubit.dart';
import 'package:movie_app/features/home/presentation/home/view/home_page.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_error_view.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_shimmer.dart';
import 'package:movie_app/navigation/main_screen.dart';
import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/errors.dart';

class _MockGetHomeMoviesUseCase extends Mock implements GetHomeMoviesUseCase {}

class _MockGetMoviesByGenreUseCase extends Mock
    implements GetMoviesByGenreUseCase {}

void main() {
  late _MockGetHomeMoviesUseCase homeUseCase;
  late _MockGetMoviesByGenreUseCase genreUseCase;
  late Toaster toaster;

  const movies = [
    MovieEntity(
      id: 101,
      title: 'Baby Driver',
      year: 2017,
      rating: 7.7,
      posterUrl: '',
      backgroundUrl: '',
      genres: ['Action'],
    ),
    MovieEntity(
      id: 102,
      title: '1917',
      year: 2019,
      rating: 8.2,
      posterUrl: '',
      backgroundUrl: '',
      genres: ['Drama'],
    ),
    MovieEntity(
      id: 103,
      title: 'Captain America',
      year: 2011,
      rating: 7.7,
      posterUrl: '',
      backgroundUrl: '',
      genres: ['Action'],
    ),
  ];

  const dramaMovies = [
    MovieEntity(
      id: 201,
      title: 'The Shawshank Redemption',
      year: 1994,
      rating: 9.3,
      posterUrl: '',
      backgroundUrl: '',
      genres: ['Drama'],
    ),
  ];

  const feed = HomeFeedEntity(
    featured: movies,
    genreMovies: movies,
    genreTitle: 'Action',
  );

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() async {
    await getIt.reset();
    homeUseCase = _MockGetHomeMoviesUseCase();
    genreUseCase = _MockGetMoviesByGenreUseCase();
    toaster = Toaster();
    getIt.registerSingleton<Toaster>(toaster);
    getIt.registerFactory<HomeCubit>(
      () => HomeCubit(homeUseCase, genreUseCase),
    );
  });

  tearDown(() async {
    await getIt.reset();
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      scaffoldMessengerKey: toaster.messengerKey,
      home: Scaffold(body: child),
    );
  }

  testWidgets('homePage_showsShimmerWhileLoadingThenRendersContent', (
    tester,
  ) async {
    final completer = Completer<ApiResult<HomeFeedEntity>>();
    when(() => homeUseCase()).thenAnswer((_) => completer.future);

    await tester.pumpWidget(wrap(const HomePage()));
    await tester.pump();

    expect(find.byType(HomeShimmer), findsOneWidget);

    completer.complete(const Success(feed));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.bySemanticsLabel('Available Now'), findsOneWidget);
    expect(find.bySemanticsLabel('Watch Now'), findsOneWidget);
    expect(find.text('Action'), findsOneWidget);
    expect(find.text('See More'), findsOneWidget);
    expect(find.text('7.7'), findsWidgets);
  });

  testWidgets('homePage_showsErrorViewAndRetriesOnTap', (tester) async {
    when(() => homeUseCase()).thenAnswer(
      (_) async => const Failure(
        exception: NetworkError(message: 'Network down'),
        message: 'Network down',
      ),
    );

    await tester.pumpWidget(wrap(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.byType(HomeErrorView), findsOneWidget);
    expect(find.text('Network down'), findsOneWidget);

    when(() => homeUseCase()).thenAnswer((_) async => const Success(feed));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Available Now'), findsOneWidget);
  });

  testWidgets('mainScreen_rotatesGenreWhenReturningToHomeTab', (tester) async {
    when(() => homeUseCase()).thenAnswer((_) async => const Success(feed));
    when(
      () => genreUseCase('drama'),
    ).thenAnswer((_) async => const Success(dramaMovies));

    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: toaster.messengerKey,
        home: const MainScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Action'), findsOneWidget);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('9.3'), findsOneWidget);
    verify(() => genreUseCase('drama')).called(1);
  });
}
