import 'package:movie_app/models/movie_details_model.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/services/yts_api_service.dart';

/// Abstraction for fetching movie catalogs and details (Dependency Inversion Principle).
abstract interface class MovieRepository {
  Future<MoviesPage> getMoviesPage({
    int limit = 50,
    int page = 1,
    String? genre,
  });

  Future<MovieDetailsModel> getMovieDetails(int movieId);
}

/// YTS-backed implementation of [MovieRepository].
class YtsMovieRepository implements MovieRepository {
  final YtsApiService _apiService;

  YtsMovieRepository({YtsApiService? apiService})
      : _apiService = apiService ?? YtsApiService();

  @override
  Future<MoviesPage> getMoviesPage({
    int limit = 50,
    int page = 1,
    String? genre,
  }) {
    return _apiService.getMoviesPage(
      limit: limit,
      page: page,
      genre: genre,
    );
  }

  @override
  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    final detailsFuture = _apiService.getMovieDetails(movieId);
    final suggestionsFuture = _safeGetSuggestions(movieId);

    final details = await detailsFuture;
    final similarMovies = await suggestionsFuture;

    return MovieDetailsModel(
      movie: details.movie,
      likeCount: details.likeCount,
      backgroundImage: details.backgroundImage,
      trailerCode: details.trailerCode,
      screenshots: details.screenshots,
      cast: details.cast,
      similarMovies: similarMovies,
    );
  }

  Future<List<MovieModel>> _safeGetSuggestions(int movieId) async {
    try {
      return await _apiService.getMovieSuggestions(movieId);
    } catch (_) {
      return const [];
    }
  }
}
