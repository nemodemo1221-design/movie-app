import 'package:movie_app/network/api_result.dart';

import '../entities/movie_entity.dart';

abstract class HomeRepository {
  Future<ApiResult<HomeFeedEntity>> getHomeFeed();

  Future<ApiResult<List<MovieEntity>>> getMoviesByGenre(String genre);

  Future<ApiResult<List<MovieEntity>>> searchMovies(String query);
}
