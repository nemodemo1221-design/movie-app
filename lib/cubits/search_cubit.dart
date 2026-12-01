import 'dart:async';

import 'package:movie_app/core/base/base_cubit.dart';
import 'package:movie_app/cubits/search_states.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/domain/use_case/search_movies_usecase.dart';
import 'package:movie_app/network/api_result.dart';
import 'package:movie_app/network/resources.dart';

class SearchCubit
    extends BaseCubit<SearchStates, SearchAction, SearchNavigationAction> {
  final SearchMoviesUseCase _searchMovies;
  Timer? _debounce;
  int _requestId = 0;

  SearchCubit(this._searchMovies) : super(const SearchStates());

  @override
  Future<void> doAction(SearchAction action) async {
    switch (action) {
      case SearchQueryChangedAction(:final query):
        _handleQueryChange(query);
      case SearchMoviesAction(:final query):
        await _loadMovies(query);
      case TapSearchMovieAction(:final movie):
        emitNavigation(ShowSearchMovieInfo(movie));
    }
  }

  void _handleQueryChange(String value) {
    _debounce?.cancel();
    _requestId++;
    final query = value.trim();
    if (query.isEmpty) {
      emit(
        state.copyWith(query: value, moviesResource: const Resources.initial()),
      );
      return;
    }
    emit(
      state.copyWith(query: value, moviesResource: const Resources.loading()),
    );
    _debounce = Timer(const Duration(milliseconds: 350), () {
      doAction(SearchMoviesAction(query));
    });
  }

  Future<void> _loadMovies(String query) async {
    final requestId = _requestId;
    emit(state.copyWith(moviesResource: const Resources.loading()));
    final result = await _searchMovies(query);
    if (isClosed || requestId != _requestId) return;
    switch (result) {
      case Success<List<MovieEntity>>(:final data):
        emit(
          state.copyWith(
            moviesResource: Resources.success(data: data ?? const []),
          ),
        );
      case Failure<List<MovieEntity>>(:final exception, :final message):
        emit(
          state.copyWith(
            moviesResource: Resources.failure(
              exception: exception,
              message: message,
            ),
          ),
        );
    }
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
