import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:movie_app/features/home/data/datasource/remote/home_remote_data_source.dart';
import 'package:movie_app/features/home/data/mapper/home_mapper.dart';
import 'package:movie_app/features/home/data/model/movie_dto.dart';
import 'package:movie_app/features/home/data/repository/home_repository_impl.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/errors.dart';

class _MockRemoteDataSource extends Mock implements HomeRemoteDataSource {}

void main() {
  late _MockRemoteDataSource remoteDataSource;
  late HomeRepositoryImpl repository;

  setUp(() {
    remoteDataSource = _MockRemoteDataSource();
    repository = HomeRepositoryImpl(remoteDataSource, const HomeMapper());
  });

  group('HomeRepositoryImpl', () {
    test('getHomeFeed_returnsSuccessWithFeaturedAndActionMovies', () async {
      when(
        () => remoteDataSource.fetchMovies(sortBy: 'download_count', limit: 15),
      ).thenAnswer(
        (_) async => const [MovieDto(id: 1, title: '1917', rating: 7.7)],
      );
      when(
        () => remoteDataSource.fetchMovies(
          genre: 'action',
          sortBy: 'rating',
          limit: 20,
        ),
      ).thenAnswer(
        (_) async => const [
          MovieDto(id: 2, title: 'Captain America', rating: 7.7),
        ],
      );

      final result = await repository.getHomeFeed();

      expect(result, isA<Success<HomeFeedEntity>>());
      final feed = (result as Success<HomeFeedEntity>).data!;
      expect(feed.featured.single.title, '1917');
      expect(feed.genreMovies.single.title, 'Captain America');
      expect(feed.genreTitle, 'Action');
    });

    test('getHomeFeed_mapsDioConnectionErrorToNetworkError', () async {
      when(
        () => remoteDataSource.fetchMovies(
          sortBy: any(named: 'sortBy'),
          limit: any(named: 'limit'),
          genre: any(named: 'genre'),
          minimumRating: any(named: 'minimumRating'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: 'list_movies.json'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repository.getHomeFeed();

      expect(result, isA<Failure<HomeFeedEntity>>());
      final failure = result as Failure<HomeFeedEntity>;
      expect(failure.exception, isA<NetworkError>());
    });

    test('getMoviesByGenre_returnsMappedListOnSuccess', () async {
      when(
        () => remoteDataSource.fetchMovies(
          genre: 'action',
          sortBy: 'rating',
          limit: 20,
        ),
      ).thenAnswer(
        (_) async => const [MovieDto(id: 9, title: 'The Dark Knight')],
      );

      final result = await repository.getMoviesByGenre('action');

      expect(result, isA<Success<List<MovieEntity>>>());
      final list = (result as Success<List<MovieEntity>>).data!;
      expect(list.single.title, 'The Dark Knight');
    });
  });
}
