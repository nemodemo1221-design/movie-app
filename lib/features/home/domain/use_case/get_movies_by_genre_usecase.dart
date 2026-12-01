import 'package:movie_app/network/api_result.dart';

import '../entities/movie_entity.dart';
import '../repository/home_repository.dart';

class GetMoviesByGenreUseCase {
  final HomeRepository _repository;

  const GetMoviesByGenreUseCase(this._repository);

  Future<ApiResult<List<MovieEntity>>> call(String genre) {
    return _repository.getMoviesByGenre(genre);
  }
}
