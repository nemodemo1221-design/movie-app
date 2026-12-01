import 'package:dio/dio.dart';
import 'package:movie_app/features/home/data/model/movie_dto.dart';

abstract class HomeRemoteDataSource {
  Future<List<MovieDto>> fetchMovies({
    String? genre,
    String? query,
    String sortBy = 'download_count',
    int limit = 20,
    int minimumRating = 6,
  });

  Future<List<MovieDto>> searchMovies(String query);
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio _dio;

  const HomeRemoteDataSourceImpl(this._dio);

  @override
  Future<List<MovieDto>> fetchMovies({
    String? genre,
    String? query,
    String sortBy = 'download_count',
    int limit = 20,
    int minimumRating = 6,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      'list_movies.json',
      queryParameters: <String, dynamic>{
        'limit': limit,
        'sort_by': sortBy,
        'minimum_rating': minimumRating,
        if (genre != null && genre.isNotEmpty) 'genre': genre,
        if (query != null && query.trim().isNotEmpty)
          'query_term': query.trim(),
      },
    );
    final payload = response.data;
    if (payload == null) {
      throw const FormatException('Empty response from movie service.');
    }
    final parsed = MoviesListResponse.fromJson(payload);
    if (parsed.status != 'ok') {
      throw FormatException(
        parsed.statusMessage ?? 'Movie service could not load movies.',
      );
    }
    return parsed.movies;
  }

  @override
  Future<List<MovieDto>> searchMovies(String query) {
    return fetchMovies(query: query);
  }
}
