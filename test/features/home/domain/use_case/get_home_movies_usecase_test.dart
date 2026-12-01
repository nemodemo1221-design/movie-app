import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/repository/home_repository.dart';
import 'package:movie_app/features/home/domain/use_case/get_home_movies_usecase.dart';
import 'package:movie_app/network/api_result.dart';

class _MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late _MockHomeRepository repository;
  late GetHomeMoviesUseCase useCase;

  setUp(() {
    repository = _MockHomeRepository();
    useCase = GetHomeMoviesUseCase(repository);
  });

  test('call_delegatesToRepositoryAndReturnsFeed', () async {
    const feed = HomeFeedEntity(
      featured: [
        MovieEntity(
          id: 1,
          title: '1917',
          year: 2019,
          rating: 7.7,
          posterUrl: 'https://example.com/1917.jpg',
          backgroundUrl: 'https://example.com/1917-bg.jpg',
          genres: ['Drama'],
        ),
      ],
      genreMovies: [],
      genreTitle: 'Action',
    );
    when(
      () => repository.getHomeFeed(),
    ).thenAnswer((_) async => const Success(feed));

    final result = await useCase();

    expect(result, isA<Success<HomeFeedEntity>>());
    expect((result as Success<HomeFeedEntity>).data, feed);
    verify(() => repository.getHomeFeed()).called(1);
  });
}
