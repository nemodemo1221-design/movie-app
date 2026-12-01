import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/colors/app_colors.dart';
import 'package:movie_app/core/services/toaster.dart';
import 'package:movie_app/di/injection.dart';
import 'package:movie_app/features/home/domain/entities/movie_entity.dart';
import 'package:movie_app/features/home/presentation/home/widgets/movie_poster_card.dart';
import 'package:movie_app/network/resources.dart';
import 'package:shimmer/shimmer.dart';

import 'search_cubit.dart';
import 'search_states.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final SearchCubit _cubit = getIt<SearchCubit>();
  late final TextEditingController _controller;
  StreamSubscription<SearchNavigationAction>? _navigationSubscription;

  @override
  void initState() {
    super.initState();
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
        getIt<Toaster>().showInfo('${movie.title} (${movie.year})');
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
              const _SearchHeading(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _SearchField(controller: _controller),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<SearchCubit, SearchStates>(
                  builder: (context, state) => _SearchResults(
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

class _SearchHeading extends StatelessWidget {
  const _SearchHeading();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 5, 14, 14),
      child: Text(
        'Search',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: AppColors.white.withValues(alpha: 0.5),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;

  const _SearchField({required this.controller});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SearchCubit>();
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        onChanged: (query) => cubit.doAction(SearchQueryChangedAction(query)),
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: AppColors.white),
        cursorColor: AppColors.yellow,
        decoration: InputDecoration(
          hintText: 'Search',
          hintStyle: TextStyle(
            color: AppColors.white.withValues(alpha: 0.6),
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.white,
            size: 21,
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 40),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: 'Clear search',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      controller.clear();
                      cubit.doAction(const SearchQueryChangedAction(''));
                    },
                  ),
          ),
          filled: true,
          fillColor: AppColors.grey,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: const BorderSide(color: AppColors.yellow, width: 1),
          ),
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  final Resources<List<MovieEntity>> resource;
  final VoidCallback onRetry;
  final ValueChanged<MovieEntity> onMovieTap;

  const _SearchResults({
    required this.resource,
    required this.onRetry,
    required this.onMovieTap,
  });

  @override
  Widget build(BuildContext context) {
    return switch (resource.status) {
      Status.initial => const _SearchMessage(
        icon: Icons.movie_filter_outlined,
        message: 'Search for a movie',
      ),
      Status.loading => const _MoviePosterGrid.loading(),
      Status.success =>
        (resource.data ?? const <MovieEntity>[]).isEmpty
            ? const _SearchMessage(
                icon: Icons.search_off_rounded,
                message: 'No movies found',
              )
            : _MoviePosterGrid(movies: resource.data!, onMovieTap: onMovieTap),
      Status.error => _SearchMessage(
        icon: Icons.wifi_off_rounded,
        message: resource.message ?? 'Could not load movies',
        onRetry: onRetry,
      ),
    };
  }
}

class _MoviePosterGrid extends StatelessWidget {
  final List<MovieEntity> movies;
  final ValueChanged<MovieEntity>? onMovieTap;
  final bool isLoading;

  const _MoviePosterGrid({required this.movies, required this.onMovieTap})
    : isLoading = false;

  const _MoviePosterGrid.loading()
    : movies = const [],
      onMovieTap = null,
      isLoading = true;

  @override
  Widget build(BuildContext context) {
    final itemCount = isLoading ? 8 : movies.length;
    return GridView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 94),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.69,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) => LayoutBuilder(
        builder: (context, constraints) {
          if (isLoading) {
            return _PosterSkeleton(
              width: constraints.maxWidth,
              height: constraints.maxHeight,
            );
          }
          final movie = movies[index];
          return MoviePosterCard(
            key: ValueKey(movie.id),
            movie: movie,
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            borderRadius: 12,
            onTap: () => onMovieTap?.call(movie),
          );
        },
      ),
    );
  }
}

class _PosterSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const _PosterSkeleton({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Shimmer.fromColors(
        baseColor: AppColors.grey,
        highlightColor: AppColors.white.withValues(alpha: 0.16),
        child: Container(width: width, height: height, color: AppColors.grey),
      ),
    );
  }
}

class _SearchMessage extends StatelessWidget {
  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  const _SearchMessage({
    required this.icon,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: AppColors.white.withValues(alpha: 0.55),
              size: 44,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.white.withValues(alpha: 0.65),
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onRetry, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }
}
