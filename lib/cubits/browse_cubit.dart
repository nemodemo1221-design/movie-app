import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/cubits/browse_state.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/services/yts_api_service.dart';

class _GenrePageCache {
  final List<MovieModel> movies;
  final int currentPage;
  final bool hasMore;

  const _GenrePageCache({
    required this.movies,
    required this.currentPage,
    required this.hasMore,
  });
}

/// Manages fetching paginated YTS movies and per-genre API filtering.
class BrowseCubit extends Cubit<BrowseState> {
  static const String allGenre = 'All';
  static const int _pageLimit = 50;

  final MovieRepository _repository;
  final Map<String, _GenrePageCache> _genreCache = {};
  String _activeGenre = allGenre;

  BrowseCubit({MovieRepository? repository})
      : _repository = repository ?? YtsMovieRepository(),
        super(const BrowseInitial());

  /// Fetches page 1 of movies (or refreshes the active genre) from [MovieRepository].
  Future<void> fetchMovies({String? initialGenre}) async {
    if (initialGenre != null && initialGenre.trim().isNotEmpty) {
      _activeGenre = initialGenre.trim();
    }
    _genreCache.clear();
    final targetGenre = _activeGenre;
    emit(const BrowseLoading());
    try {
      final pageResult = await _repository.getMoviesPage(
        limit: _pageLimit,
        page: 1,
        genre: targetGenre == allGenre ? null : targetGenre,
      );
      if (isClosed) return;
      if (_activeGenre != targetGenre) {
        await fetchMovies();
        return;
      }

      final genres = _mergeGenres(
        [allGenre, if (targetGenre != allGenre) targetGenre],
        pageResult.movies,
      );
      _genreCache[targetGenre] = _GenrePageCache(
        movies: pageResult.movies,
        currentPage: pageResult.currentPage,
        hasMore: pageResult.hasMore,
      );

      emit(
        BrowseLoaded(
          filteredMovies: pageResult.movies,
          genres: genres,
          selectedGenre: targetGenre,
          currentPage: pageResult.currentPage,
          hasMore: pageResult.hasMore,
        ),
      );
    } on YtsApiException catch (error) {
      if (!isClosed) emit(BrowseError(error.message));
    } catch (_) {
      if (!isClosed) {
        emit(const BrowseError('Unable to load movies. Please try again.'));
      }
    }
  }

  /// Switches to [genre], using cached results or fetching page 1 from the API.
  Future<void> selectGenre(String genre) async {
    final trimmed = genre.trim();
    if (trimmed.isEmpty) return;

    final currentState = state;
    if (currentState is! BrowseLoaded) {
      _activeGenre = trimmed;
      if (currentState is BrowseInitial || currentState is BrowseError) {
        await fetchMovies();
      }
      return;
    }
    if (currentState.selectedGenre == trimmed && !currentState.isLoadingGenre) {
      return;
    }

    _activeGenre = trimmed;
    final cached = _genreCache[trimmed];
    if (cached != null) {
      emit(
        currentState.copyWith(
          selectedGenre: trimmed,
          genres: _mergeGenres([...currentState.genres, trimmed], cached.movies),
          filteredMovies: cached.movies,
          currentPage: cached.currentPage,
          hasMore: cached.hasMore,
          isLoadingGenre: false,
          isLoadingMore: false,
        ),
      );
      return;
    }

    emit(
      currentState.copyWith(
        selectedGenre: trimmed,
        genres: _mergeGenres([...currentState.genres, trimmed], const []),
        isLoadingGenre: true,
        isLoadingMore: false,
      ),
    );

    try {
      final pageResult = await _repository.getMoviesPage(
        limit: _pageLimit,
        page: 1,
        genre: trimmed == allGenre ? null : trimmed,
      );
      if (isClosed || _activeGenre != trimmed) return;

      final latestState = state;
      final existingGenres =
          latestState is BrowseLoaded ? latestState.genres : currentState.genres;
      final genres = _mergeGenres(
        [...existingGenres, trimmed],
        pageResult.movies,
      );

      _genreCache[trimmed] = _GenrePageCache(
        movies: pageResult.movies,
        currentPage: pageResult.currentPage,
        hasMore: pageResult.hasMore,
      );

      emit(
        BrowseLoaded(
          filteredMovies: pageResult.movies,
          genres: genres,
          selectedGenre: trimmed,
          currentPage: pageResult.currentPage,
          hasMore: pageResult.hasMore,
        ),
      );
    } on YtsApiException catch (error) {
      if (!isClosed && _activeGenre == trimmed) {
        emit(BrowseError(error.message));
      }
    } catch (_) {
      if (!isClosed && _activeGenre == trimmed) {
        emit(const BrowseError('Unable to load movies. Please try again.'));
      }
    }
  }

  /// Appends the next page of movies for the active genre when available.
  Future<void> loadMoreMovies() async {
    final currentState = state;
    if (currentState is! BrowseLoaded) return;
    if (currentState.isLoadingMore ||
        currentState.isLoadingGenre ||
        !currentState.hasMore) {
      return;
    }

    final requestedGenre = currentState.selectedGenre;
    final nextPage = currentState.currentPage + 1;
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final pageResult = await _repository.getMoviesPage(
        limit: _pageLimit,
        page: nextPage,
        genre: requestedGenre == allGenre ? null : requestedGenre,
      );
      if (isClosed || _activeGenre != requestedGenre) return;

      final mergedMovies = _deduplicateAppend(
        currentState.filteredMovies,
        pageResult.movies,
      );
      final genres = _mergeGenres(currentState.genres, pageResult.movies);

      _genreCache[requestedGenre] = _GenrePageCache(
        movies: mergedMovies,
        currentPage: pageResult.currentPage,
        hasMore: pageResult.hasMore,
      );

      emit(
        currentState.copyWith(
          filteredMovies: mergedMovies,
          genres: genres,
          currentPage: pageResult.currentPage,
          hasMore: pageResult.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      if (!isClosed && _activeGenre == requestedGenre) {
        emit(currentState.copyWith(isLoadingMore: false));
      }
    }
  }

  List<MovieModel> _deduplicateAppend(
    List<MovieModel> existing,
    List<MovieModel> incoming,
  ) {
    final seenIds = existing.map((movie) => movie.id).toSet();
    final combined = List<MovieModel>.from(existing);
    for (final movie in incoming) {
      if (seenIds.add(movie.id)) {
        combined.add(movie);
      }
    }
    return combined;
  }

  List<String> _mergeGenres(
    List<String> existingGenres,
    List<MovieModel> movies,
  ) {
    final genreSet = <String>{
      for (final g in existingGenres)
        if (g != allGenre && g.trim().isNotEmpty) g.trim(),
    };
    for (final movie in movies) {
      for (final genre in movie.genres) {
        final trimmed = genre.trim();
        if (trimmed.isNotEmpty) {
          genreSet.add(trimmed);
        }
      }
    }
    final sortedGenres = genreSet.toList()..sort();
    return [allGenre, ...sortedGenres];
  }
}
