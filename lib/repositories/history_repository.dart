import 'package:movie_app/models/movie_model.dart';

/// Abstraction for retrieving and saving watched movie history.
abstract interface class HistoryRepository {
  List<MovieModel> getHistoryMovies();
}

/// Default empty [HistoryRepository]; movies are added only when watched.
class EmptyHistoryRepository implements HistoryRepository {
  const EmptyHistoryRepository();

  @override
  List<MovieModel> getHistoryMovies() => const [];
}
