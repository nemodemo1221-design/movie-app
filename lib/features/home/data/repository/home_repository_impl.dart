import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/safe_call.dart';

import '../../domain/entities/movie_entity.dart';
import '../../domain/repository/home_repository.dart';
import '../datasource/remote/home_remote_data_source.dart';
import '../mapper/home_mapper.dart';

class HomeRepositoryImpl implements HomeRepository {
  final HomeRemoteDataSource _remoteDataSource;
  final HomeMapper _mapper;

  const HomeRepositoryImpl(this._remoteDataSource, this._mapper);

  @override
  Future<ApiResult<HomeFeedEntity>> getHomeFeed() {
    return safeCall(() async {
      final results = await Future.wait([
        _remoteDataSource.fetchMovies(sortBy: 'download_count', limit: 15),
        _remoteDataSource.fetchMovies(
          genre: 'action',
          sortBy: 'rating',
          limit: 20,
        ),
      ]);
      return HomeFeedEntity(
        featured: _mapper.toEntityList(results[0]),
        genreMovies: _mapper.toEntityList(results[1]),
        genreTitle: 'Action',
      );
    });
  }

  @override
  Future<ApiResult<List<MovieEntity>>> getMoviesByGenre(String genre) {
    return safeCall(() async {
      final dtos = await _remoteDataSource.fetchMovies(
        genre: genre,
        sortBy: 'rating',
        limit: 20,
      );
      return _mapper.toEntityList(dtos);
    });
  }

  @override
  Future<ApiResult<List<MovieEntity>>> searchMovies(String query) {
    return safeCall(() async {
      final dtos = await _remoteDataSource.searchMovies(query.trim());
      return _mapper.toEntityList(dtos);
    });
  }
}
