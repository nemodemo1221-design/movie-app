import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/cubits/search_cubit.dart';
import 'package:movie_app/cubits/search_states.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/features/home/presentation/search/widgets/search_field.dart';
import 'package:movie_app/features/home/presentation/search/widgets/search_heading.dart';
import 'package:movie_app/features/home/presentation/search/widgets/search_results.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final SearchCubit _cubit;
  late final TextEditingController _controller;
  StreamSubscription<SearchNavigationAction>? _navigationSubscription;

  @override
  void initState() {
    super.initState();
    if (!getIt.isRegistered<SearchCubit>()) {
      configureDependencies();
    }
    _cubit = getIt<SearchCubit>();
    _controller = TextEditingController();
    _navigationSubscription = _cubit.navigation.listen(_handleNavigation);
  }

  @override
  void dispose() {
    _navigationSubscription?.cancel();
    _controller.dispose();
    _cubit.close();
    super.dispose();
  }

  void _searchCurrentQuery() {
    _cubit.doAction(SearchQueryChangedAction(_controller.text));
  }

  void _handleNavigation(SearchNavigationAction action) {
    switch (action) {
      case ShowSearchMovieInfo(:final movie):
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => MovieDetailsScreen(movieId: movie.id),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SearchCubit>.value(
      value: _cubit,
      child: ColoredBox(
        color: AppColors.darkBlack,
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SearchHeading(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: SearchField(controller: _controller),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<SearchCubit, SearchStates>(
                  builder: (context, state) => SearchResults(
                    resource: state.moviesResource,
                    onRetry: _searchCurrentQuery,
                    onMovieTap: (movie) =>
                        _cubit.doAction(TapSearchMovieAction(movie)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
