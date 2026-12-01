import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/cubits/home_states.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/use_case/get_home_movies_usecase.dart';
import 'package:movie_app/features/home/domain/use_case/get_movies_by_genre_usecase.dart';
import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/resources.dart';

class HomeCubit
    extends BaseCubit<HomeStates, HomeAction, HomeNavigationAction> {
  static const List<String> genreRotation = <String>[
    'Action',
    'Drama',
    'Comedy',
    'Adventure',
    'Sci-Fi',
    'Thriller',
    'Animation',
    'Crime',
    'Romance',
    'Horror',
  ];

  final GetHomeMoviesUseCase _getHomeMoviesUseCase;
  final GetMoviesByGenreUseCase _getMoviesByGenreUseCase;

  HomeCubit(this._getHomeMoviesUseCase, this._getMoviesByGenreUseCase)
      : super(const HomeStates());

  @override
  Future<void> doAction(HomeAction action) async {
    switch (action) {
      case LoadHomeMoviesAction():
        await _loadHomeMovies(showLoading: true);
      case RefreshHomeMoviesAction():
        await _loadHomeMovies(showLoading: state.featuredResource.data == null);
      case RotateGenreSectionAction():
        await _rotateGenreSection();
      case SelectFeaturedMovieAction(:final index):
        _selectFeatured(index);
      case TapMovieAction(:final movie):
        emitNavigation(NavigateToMovieDetails(movie));
      case SeeMoreGenreAction(:final genre):
        emitNavigation(NavigateToSeeMoreGenre(genre));
    }
  }

  Future<void> _loadHomeMovies({required bool showLoading}) async {
    if (showLoading) {
      emit(
        state.copyWith(
          featuredResource: const Resources.loading(),
          genreResource: const Resources.loading(),
        ),
      );
    }
    final result = await _getHomeMoviesUseCase();
    switch (result) {
      case Success<HomeFeedEntity>(:final data):
        _handleHomeSuccess(data);
      case Failure<HomeFeedEntity>(:final exception, :final message):
        _handleHomeFailure(exception, message);
    }
  }

  Future<void> _rotateGenreSection() async {
    if (state.featuredResource.isLoading || state.genreResource.isLoading) {
      return;
    }
    final nextGenre = _pickNextGenre(state.currentGenreTitle);
    emit(
      state.copyWith(
        currentGenreTitle: nextGenre,
        genreResource: Resources.loading(data: state.genreResource.data),
      ),
    );
    final result = await _getMoviesByGenreUseCase(nextGenre.toLowerCase());
    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        emit(
          state.copyWith(
            genreResource: Resources.success(data: data ?? const []),
          ),
        );
      case Failure<List<MovieEntity>>(:final exception, :final message):
        emit(
          state.copyWith(
            genreResource: Resources.failure(
              exception: exception,
              message: message,
              data: state.genreResource.data,
            ),
          ),
        );
        emitNavigation(ShowHomeErrorToast(message));
    }
  }

  void _handleHomeSuccess(HomeFeedEntity? feed) {
    final featured = feed?.featured ?? const <MovieEntity>[];
    final genreMovies = feed?.genreMovies ?? const <MovieEntity>[];
    final initialIndex = featured.length > 1 ? 1 : 0;
    emit(
      state.copyWith(
        featuredResource: Resources.success(data: featured),
        genreResource: Resources.success(data: genreMovies),
        currentGenreTitle: feed?.genreTitle ?? genreRotation.first,
        selectedFeaturedIndex: initialIndex,
      ),
    );
  }

  void _handleHomeFailure(dynamic exception, String message) {
    final hadCachedData = state.featuredResource.data != null;
    emit(
      state.copyWith(
        featuredResource: Resources.failure(
          exception: exception,
          message: message,
          data: state.featuredResource.data,
        ),
        genreResource: Resources.failure(
          exception: exception,
          message: message,
          data: state.genreResource.data,
        ),
      ),
    );
    if (hadCachedData) {
      emitNavigation(ShowHomeErrorToast(message));
    }
  }

  String _pickNextGenre(String current) {
    final currentIndex = genreRotation.indexOf(current);
    final nextIndex =
        currentIndex < 0 ? 0 : (currentIndex + 1) % genreRotation.length;
    return genreRotation[nextIndex];
  }

  void _selectFeatured(int index) {
    final featured = state.featuredResource.data ?? const <MovieEntity>[];
    if (index < 0 || index >= featured.length) return;
    if (index == state.selectedFeaturedIndex) return;
    emit(state.copyWith(selectedFeaturedIndex: index));
  }
}
