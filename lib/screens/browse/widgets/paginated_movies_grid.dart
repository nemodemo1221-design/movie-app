import 'package:flutter/material.dart';
import 'package:movie_app/core/constants/app_colors.dart';
import 'package:movie_app/core/widgets/movie_poster_card.dart';
import 'package:movie_app/models/movie_model.dart';

class PaginatedMoviesGrid extends StatefulWidget {
  final List<MovieModel> movies;
  final bool isLoadingMore;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;
  final ValueChanged<MovieModel> onMovieTap;

  const PaginatedMoviesGrid({
    super.key,
    required this.movies,
    required this.isLoadingMore,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onMovieTap,
  });

  @override
  State<PaginatedMoviesGrid> createState() => _PaginatedMoviesGridState();
}

class _PaginatedMoviesGridState extends State<PaginatedMoviesGrid> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      widget.onLoadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.yellow,
      backgroundColor: AppColors.grey,
      onRefresh: widget.onRefresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final movie = widget.movies[index];
                  return MoviePosterCard(
                    movie: movie,
                    borderRadius: 16,
                    showInfoOverlay: true,
                    onTap: () => widget.onMovieTap(movie),
                  );
                },
                childCount: widget.movies.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.67,
              ),
            ),
          ),
          if (widget.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 20),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.yellow),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
