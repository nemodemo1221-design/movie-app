import 'package:movie_app/models/movie_model.dart';

/// Base state for the Browse screen Cubit.
sealed class BrowseState {
  const BrowseState();
}

/// Initial state before movies have been requested.
class BrowseInitial extends BrowseState {
  const BrowseInitial();
}

/// Loading state while fetching the initial movie catalog.
class BrowseLoading extends BrowseState {
  const BrowseLoading();
}

/// Loaded state containing the active genre's movies, genres, and pagination info.
class BrowseLoaded extends BrowseState {
  final List<MovieModel> filteredMovies;
  final List<String> genres;
  final String selectedGenre;
  final int currentPage;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isLoadingGenre;

  const BrowseLoaded({
    required this.filteredMovies,
    required this.genres,
    required this.selectedGenre,
    this.currentPage = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.isLoadingGenre = false,
  });

  BrowseLoaded copyWith({
    List<MovieModel>? filteredMovies,
    List<String>? genres,
    String? selectedGenre,
    int? currentPage,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isLoadingGenre,
  }) {
    return BrowseLoaded(
      filteredMovies: filteredMovies ?? this.filteredMovies,
      genres: genres ?? this.genres,
      selectedGenre: selectedGenre ?? this.selectedGenre,
      currentPage: currentPage ?? this.currentPage,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isLoadingGenre: isLoadingGenre ?? this.isLoadingGenre,
    );
  }
}

/// Error state emitted when fetching movies fails.
class BrowseError extends BrowseState {
  final String message;

  const BrowseError(this.message);
}
