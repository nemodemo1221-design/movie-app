import 'package:movie_app/network/api_result.dart';

import '../entities/movie_entity.dart';
import '../repository/home_repository.dart';

class GetHomeMoviesUseCase {
  final HomeRepository _repository;

  const GetHomeMoviesUseCase(this._repository);

  Future<ApiResult<HomeFeedEntity>> call() => _repository.getHomeFeed();
}
