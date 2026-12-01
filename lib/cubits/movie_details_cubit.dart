import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/cubits/movie_details_state.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/services/yts_api_service.dart';

/// Manages loading full movie details and local bookmark state via [MovieRepository].
class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final MovieRepository _repository;

  MovieDetailsCubit({MovieRepository? repository})
      : _repository = repository ?? YtsMovieRepository(),
        super(const MovieDetailsInitial());

  /// Loads movie details, screenshots, cast, and similar movies for [movieId].
  Future<void> fetchMovieDetails(
    int movieId, {
    bool initialBookmarked = false,
  }) async {
    emit(const MovieDetailsLoading());
    try {
      final details = await _repository.getMovieDetails(movieId);
      if (isClosed) return;
      emit(
        MovieDetailsLoaded(
          details: details,
          isBookmarked: initialBookmarked,
        ),
      );
    } on YtsApiException catch (error) {
      if (!isClosed) emit(MovieDetailsError(error.message));
    } catch (_) {
      if (!isClosed) {
        emit(
          const MovieDetailsError(
            'Unable to load movie details. Please try again.',
          ),
        );
      }
    }
  }

  /// Toggles the visual bookmark icon state on the details header.
  void toggleBookmark() {
    final currentState = state;
    if (currentState is! MovieDetailsLoaded) return;
    emit(currentState.copyWith(isBookmarked: !currentState.isBookmarked));
  }
}
