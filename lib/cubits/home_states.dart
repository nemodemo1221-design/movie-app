import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/network/resources.dart';

class HomeStates {
  final Resources<List<MovieEntity>> featuredResource;
  final Resources<List<MovieEntity>> genreResource;
  final String currentGenreTitle;
  final int selectedFeaturedIndex;

  const HomeStates({
    this.featuredResource = const Resources.initial(),
    this.genreResource = const Resources.initial(),
    this.currentGenreTitle = 'Action',
    this.selectedFeaturedIndex = 0,
  });

  HomeStates copyWith({
    Resources<List<MovieEntity>>? featuredResource,
    Resources<List<MovieEntity>>? genreResource,
    String? currentGenreTitle,
    int? selectedFeaturedIndex,
  }) {
    return HomeStates(
      featuredResource: featuredResource ?? this.featuredResource,
      genreResource: genreResource ?? this.genreResource,
      currentGenreTitle: currentGenreTitle ?? this.currentGenreTitle,
      selectedFeaturedIndex:
          selectedFeaturedIndex ?? this.selectedFeaturedIndex,
    );
  }
}

sealed class HomeAction {}

class LoadHomeMoviesAction extends HomeAction {}

class RefreshHomeMoviesAction extends HomeAction {}

class RotateGenreSectionAction extends HomeAction {}

class SelectFeaturedMovieAction extends HomeAction {
  final int index;

  SelectFeaturedMovieAction(this.index);
}

class TapMovieAction extends HomeAction {
  final MovieEntity movie;

  TapMovieAction(this.movie);
}

class SeeMoreGenreAction extends HomeAction {
  final String genre;

  SeeMoreGenreAction(this.genre);
}

sealed class HomeNavigationAction {}

class ShowHomeErrorToast extends HomeNavigationAction {
  final String message;

  ShowHomeErrorToast(this.message);
}

class NavigateToMovieDetails extends HomeNavigationAction {
  final MovieEntity movie;

  NavigateToMovieDetails(this.movie);
}

class NavigateToSeeMoreGenre extends HomeNavigationAction {
  final String genre;

  NavigateToSeeMoreGenre(this.genre);
}
