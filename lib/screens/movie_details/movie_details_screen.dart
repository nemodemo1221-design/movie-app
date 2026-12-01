import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/cubits/movie_details_cubit.dart';
import 'package:movie_app/cubits/movie_details_state.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/movie_details/widgets/movie_details_content.dart';
import 'package:movie_app/screens/widgets/browse_error_view.dart';
import 'package:movie_app/screens/widgets/browse_loading_view.dart';

class MovieDetailsScreen extends StatelessWidget {
  static const String routeName = '/movie-details';

  final int movieId;
  final MovieRepository? repository;

  const MovieDetailsScreen({
    super.key,
    required this.movieId,
    this.repository,
  });

  @override
  Widget build(BuildContext context) {
    final initialBookmarked =
        AppCubits.maybeProfile(context)?.isInWishList(movieId) ?? false;

    return BlocProvider(
      create: (_) => MovieDetailsCubit(repository: repository)
        ..fetchMovieDetails(movieId, initialBookmarked: initialBookmarked),
      child: Scaffold(
        backgroundColor: AppColors.darkBlack,
        body: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
          builder: (context, state) {
            return switch (state) {
              MovieDetailsInitial() ||
              MovieDetailsLoading() =>
                _buildStatusScaffold(
                  context,
                  const BrowseLoadingView(),
                ),
              MovieDetailsError(:final message) => _buildStatusScaffold(
                  context,
                  BrowseErrorView(
                    message: message,
                    onRetry: () => context
                        .read<MovieDetailsCubit>()
                        .fetchMovieDetails(
                          movieId,
                          initialBookmarked: initialBookmarked,
                        ),
                  ),
                ),
              MovieDetailsLoaded(:final details, :final isBookmarked) =>
                MovieDetailsContent(
                  details: details,
                  isBookmarked: isBookmarked,
                  repository: repository,
                ),
            };
          },
        ),
      ),
    );
  }

  Widget _buildStatusScaffold(BuildContext context, Widget child) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          left: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
