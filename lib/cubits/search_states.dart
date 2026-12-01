import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/network/resources.dart';

class SearchStates {
  final Resources<List<MovieEntity>> moviesResource;
  final String query;

  const SearchStates({
    this.moviesResource = const Resources.initial(),
    this.query = '',
  });

  SearchStates copyWith({
    Resources<List<MovieEntity>>? moviesResource,
    String? query,
  }) {
    return SearchStates(
      moviesResource: moviesResource ?? this.moviesResource,
      query: query ?? this.query,
    );
  }
}

sealed class SearchAction {
  const SearchAction();
}

class SearchQueryChangedAction extends SearchAction {
  final String query;

  const SearchQueryChangedAction(this.query);
}

class SearchMoviesAction extends SearchAction {
  final String query;

  const SearchMoviesAction(this.query);
}

class TapSearchMovieAction extends SearchAction {
  final MovieEntity movie;

  const TapSearchMovieAction(this.movie);
}

sealed class SearchNavigationAction {
  const SearchNavigationAction();
}

class ShowSearchMovieInfo extends SearchNavigationAction {
  final MovieEntity movie;

  ShowSearchMovieInfo(this.movie);
}
