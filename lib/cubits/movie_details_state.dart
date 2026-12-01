import 'package:movie_app/models/movie_details_model.dart';

/// Base state for the Movie Details screen Cubit.
sealed class MovieDetailsState {
  const MovieDetailsState();
}

/// Initial state before movie details have been requested.
class MovieDetailsInitial extends MovieDetailsState {
  const MovieDetailsInitial();
}

/// Loading state while fetching movie details and similar movies.
class MovieDetailsLoading extends MovieDetailsState {
  const MovieDetailsLoading();
}

/// Loaded state containing full movie details and bookmark toggle state.
class MovieDetailsLoaded extends MovieDetailsState {
  final MovieDetailsModel details;
  final bool isBookmarked;

  const MovieDetailsLoaded({
    required this.details,
    this.isBookmarked = false,
  });

  MovieDetailsLoaded copyWith({
    MovieDetailsModel? details,
    bool? isBookmarked,
  }) {
    return MovieDetailsLoaded(
      details: details ?? this.details,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }
}

/// Error state emitted when fetching movie details fails.
class MovieDetailsError extends MovieDetailsState {
  final String message;

  const MovieDetailsError(this.message);
}
