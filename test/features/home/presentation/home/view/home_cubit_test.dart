import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/use_case/get_home_movies_usecase.dart';
import 'package:movie_app/features/home/domain/use_case/get_movies_by_genre_usecase.dart';
import 'package:movie_app/features/home/presentation/home/view/home_cubit.dart';
import 'package:movie_app/features/home/presentation/home/view/home_states.dart';
import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/errors.dart';

class _MockGetHomeMoviesUseCase extends Mock implements GetHomeMoviesUseCase {}

class _MockGetMoviesByGenreUseCase extends Mock
    implements GetMoviesByGenreUseCase {}

void main() {
  late _MockGetHomeMoviesUseCase homeUseCase;
  late _MockGetMoviesByGenreUseCase genreUseCase;

  const sampleMovies = [
    MovieEntity(
      id: 1,
      title: 'Baby Driver',
      year: 2017,
      rating: 7.6,
      posterUrl: 'https://example.com/1.jpg',
      backgroundUrl: 'https://example.com/1bg.jpg',
      genres: ['Action'],
    ),
    MovieEntity(
      id: 2,
      title: '1917',
      year: 2019,
      rating: 7.7,
      posterUrl: 'https://example.com/2.jpg',
      backgroundUrl: 'https://example.com/2bg.jpg',
      genres: ['Drama'],
    ),
  ];

  const dramaMovies = [
    MovieEntity(
      id: 3,
      title: 'Oppenheimer',
      year: 2023,
      rating: 8.3,
      posterUrl: 'https://example.com/3.jpg',
      backgroundUrl: 'https://example.com/3bg.jpg',
      genres: ['Drama'],
    ),
  ];

  const sampleFeed = HomeFeedEntity(
    featured: sampleMovies,
    genreMovies: sampleMovies,
    genreTitle: 'Action',
  );

  setUp(() {
    homeUseCase = _MockGetHomeMoviesUseCase();
    genreUseCase = _MockGetMoviesByGenreUseCase();
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeStates>(
      'loadHomeMovies_emitsLoadingThenSuccess',
      build: () {
        when(
          () => homeUseCase(),
        ).thenAnswer((_) async => const Success(sampleFeed));
        return HomeCubit(homeUseCase, genreUseCase);
      },
      act: (cubit) => cubit.doAction(LoadHomeMoviesAction()),
      expect: () => [
        isA<HomeStates>().having(
          (s) => s.featuredResource.isLoading,
          'isLoading',
          true,
        ),
        isA<HomeStates>()
            .having((s) => s.featuredResource.isSuccess, 'isSuccess', true)
            .having((s) => s.currentGenreTitle, 'genre', 'Action')
            .having((s) => s.selectedFeaturedIndex, 'selectedIndex', 1),
      ],
      verify: (_) => verify(() => homeUseCase()).called(1),
    );

    blocTest<HomeCubit, HomeStates>(
      'loadHomeMovies_emitsFailureOnError',
      build: () {
        when(() => homeUseCase()).thenAnswer(
          (_) async => const Failure(
            exception: NetworkError(message: 'No internet'),
            message: 'No internet',
          ),
        );
        return HomeCubit(homeUseCase, genreUseCase);
      },
      act: (cubit) => cubit.doAction(LoadHomeMoviesAction()),
      expect: () => [
        isA<HomeStates>().having(
          (s) => s.featuredResource.isLoading,
          'isLoading',
          true,
        ),
        isA<HomeStates>()
            .having((s) => s.featuredResource.isError, 'isError', true)
            .having(
              (s) => s.featuredResource.message,
              'message',
              'No internet',
            ),
      ],
    );

    blocTest<HomeCubit, HomeStates>(
      'rotateGenreSection_advancesFromActionToDrama',
      build: () {
        when(
          () => homeUseCase(),
        ).thenAnswer((_) async => const Success(sampleFeed));
        when(
          () => genreUseCase('drama'),
        ).thenAnswer((_) async => const Success(dramaMovies));
        return HomeCubit(homeUseCase, genreUseCase);
      },
      act: (cubit) async {
        await cubit.doAction(LoadHomeMoviesAction());
        await cubit.doAction(RotateGenreSectionAction());
      },
      expect: () => [
        isA<HomeStates>().having(
          (s) => s.featuredResource.isLoading,
          'initialLoading',
          true,
        ),
        isA<HomeStates>().having(
          (s) => s.currentGenreTitle,
          'initialGenre',
          'Action',
        ),
        isA<HomeStates>()
            .having((s) => s.currentGenreTitle, 'nextGenre', 'Drama')
            .having((s) => s.genreResource.isLoading, 'genreLoading', true),
        isA<HomeStates>()
            .having((s) => s.currentGenreTitle, 'nextGenre', 'Drama')
            .having((s) => s.genreResource.isSuccess, 'genreSuccess', true)
            .having(
              (s) => s.genreResource.data?.single.title,
              'movieTitle',
              'Oppenheimer',
            ),
      ],
      verify: (_) => verify(() => genreUseCase('drama')).called(1),
    );

    blocTest<HomeCubit, HomeStates>(
      'selectFeaturedMovie_updatesSelectedIndex',
      build: () {
        when(
          () => homeUseCase(),
        ).thenAnswer((_) async => const Success(sampleFeed));
        return HomeCubit(homeUseCase, genreUseCase);
      },
      act: (cubit) async {
        await cubit.doAction(LoadHomeMoviesAction());
        await cubit.doAction(SelectFeaturedMovieAction(0));
      },
      expect: () => [
        isA<HomeStates>().having(
          (s) => s.featuredResource.isLoading,
          'isLoading',
          true,
        ),
        isA<HomeStates>().having((s) => s.selectedFeaturedIndex, 'index', 1),
        isA<HomeStates>().having((s) => s.selectedFeaturedIndex, 'index', 0),
      ],
    );

    test('tapMovieAndSeeMore_emitNavigationEffects', () async {
      final cubit = HomeCubit(homeUseCase, genreUseCase);
      final emitted = <HomeNavigationAction>[];
      final sub = cubit.navigation.listen(emitted.add);

      await cubit.doAction(TapMovieAction(sampleMovies.first));
      await cubit.doAction(SeeMoreGenreAction('Drama'));
      await Future<void>.delayed(Duration.zero);

      expect(emitted[0], isA<NavigateToMovieDetails>());
      expect(emitted[1], isA<NavigateToSeeMoreGenre>());
      await sub.cancel();
      await cubit.close();
    });
  });
}
