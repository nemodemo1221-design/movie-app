import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/cubits/browse_cubit.dart';
import 'package:movie_app/cubits/browse_state.dart';
import 'package:movie_app/cubits/home_cubit.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/use_case/get_home_movies_usecase.dart';
import 'package:movie_app/features/home/domain/use_case/get_movies_by_genre_usecase.dart';
import 'package:movie_app/features/home/presentation/home/view/home_page.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_error_view.dart';
import 'package:movie_app/features/home/presentation/home/widgets/home_shimmer.dart';
import 'package:movie_app/models/movie_details_model.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/navigation/main_screen.dart';
import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/errors.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/browse/widgets/browse_content.dart';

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
    expect(find.text('Search for a movie'), findsOneWidget);

    await tester.tap(find.byTooltip('Home'));
    await tester.pumpAndSettle();

    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('9.3'), findsOneWidget);
    verify(() => genreUseCase('drama')).called(1);
  });

  testWidgets('seeMore_navigatesToBrowseTabWithMatchingGenreSelected', (
    tester,
  ) async {
    const dramaFeed = HomeFeedEntity(
      featured: movies,
      genreMovies: dramaMovies,
      genreTitle: 'Drama',
    );
    when(() => homeUseCase()).thenAnswer((_) async => const Success(dramaFeed));

    final browseRepo = _FakeBrowseRepository();

    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: toaster.messengerKey,
        home: MainScreen(browseRepository: browseRepo),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('See More'));
    await tester.pumpAndSettle();

    final browseElement = tester.element(find.byType(BrowseContent));
    final browseState =
        browseElement.read<BrowseCubit>().state as BrowseLoaded;
    expect(browseState.selectedGenre, 'Drama');
    expect(
      browseState.filteredMovies.map((m) => m.title),
      ['The Shawshank Redemption'],
    );
    expect(find.text('The Shawshank Redemption'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(BrowseContent),
        matching: find.text('Baby Driver'),
      ),
      findsNothing,
    );
  });
}

class _FakeBrowseRepository implements MovieRepository {
  static const List<MovieModel> _catalog = [
    MovieModel(
      id: 101,
      title: 'Baby Driver',
      year: 2017,
      rating: 7.7,
      genres: ['Action'],
    ),
    MovieModel(
      id: 201,
      title: 'The Shawshank Redemption',
      year: 1994,
      rating: 9.3,
      genres: ['Drama'],
    ),
  ];

  @override
  Future<MoviesPage> getMoviesPage({
    int limit = 50,
    int page = 1,
    String? genre,
  }) async {
    final filtered = genre == null || genre.isEmpty
        ? _catalog
        : _catalog.where((m) => m.genres.contains(genre)).toList();
    return MoviesPage(
      movies: filtered,
      currentPage: page,
      totalCount: filtered.length,
      limit: limit,
    );
  }

  @override
  Future<MovieDetailsModel> getMovieDetails(int movieId) {
    throw UnimplementedError();
  }
}
