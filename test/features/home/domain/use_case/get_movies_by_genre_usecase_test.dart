import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/repository/home_repository.dart';
import 'package:movie_app/features/home/domain/use_case/get_movies_by_genre_usecase.dart';
import 'package:movie_app/network/api_result.dart';

class _MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late _MockHomeRepository repository;
  late GetMoviesByGenreUseCase useCase;

  setUp(() {
    repository = _MockHomeRepository();
    useCase = GetMoviesByGenreUseCase(repository);
  });

  test('call_delegatesGenreFilterToRepository', () async {
    const movies = [
      MovieEntity(
        id: 5,
        title: 'Drama Film',
        year: 2020,
        rating: 7.9,
        posterUrl: 'https://example.com/drama.jpg',
        backgroundUrl: 'https://example.com/drama-bg.jpg',
        genres: ['Drama'],
      ),
    ];
    when(
      () => repository.getMoviesByGenre('drama'),
    ).thenAnswer((_) async => const Success(movies));

    final result = await useCase('drama');

    expect(result, isA<Success<List<MovieEntity>>>());
    expect((result as Success<List<MovieEntity>>).data, movies);
    verify(() => repository.getMoviesByGenre('drama')).called(1);
  });
}
