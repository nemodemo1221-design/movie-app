import 'package:flutter/material.dart';

import '../../../colors/app_colors.dart';
import '../data/home_movie_service.dart';
import '../models/movie.dart';
import '../widgets/home_bottom_nav.dart';
import '../widgets/movie_poster_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeMovieService _movieService = HomeMovieService();
  late Future<({List<Movie> featured, List<Movie> action})> _movies;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _movies = _movieService.fetchHome();
  }

  void _reload() => setState(() => _movies = _movieService.fetchHome());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBlack,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<({List<Movie> featured, List<Movie> action})>(
          future: _movies,
          builder: (context, snapshot) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _pageTitle()),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const SliverFillRemaining(child: _LoadingHome())
                else if (snapshot.hasError)
                  SliverFillRemaining(child: _LoadError(onRetry: _reload))
                else ...[
                  SliverToBoxAdapter(
                    child: _FeaturedSection(movies: snapshot.data!.featured),
                  ),
                  SliverToBoxAdapter(
                    child: _ActionSection(movies: snapshot.data!.action),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: HomeBottomNav(
        selectedIndex: _selectedTab,
        onSelected: (index) => setState(() => _selectedTab = index),
      ),
    );
  }

  Widget _pageTitle() => const Padding(
    padding: EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        'Home',
        style: TextStyle(
          color: AppColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _FeaturedSection extends StatefulWidget {
  const _FeaturedSection({required this.movies});

  final List<Movie> movies;

  @override
  State<_FeaturedSection> createState() => _FeaturedSectionState();
}

class _FeaturedSectionState extends State<_FeaturedSection> {
  final PageController _pageController = PageController(viewportFraction: 0.58);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.movies.isEmpty) return const SizedBox(height: 12);
    final compact = MediaQuery.sizeOf(context).height < 620;
    return Column(
      children: [
        const Padding(
          padding: EdgeInsetsDirectional.only(top: 2),
          child: Text(
            'Available Now',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 29,
              fontWeight: FontWeight.w800,
              fontStyle: FontStyle.italic,
              letterSpacing: -1.4,
              shadows: [Shadow(color: Colors.black54, blurRadius: 12)],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: compact ? 174 : 256,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.movies.length,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: _FeaturedMovieCard(movie: widget.movies[index]),
            ),
          ),
        ),
        const SizedBox(height: 0),
        const Text(
          'Watch Now',
          style: TextStyle(
            color: AppColors.white,
            fontSize: compact ? 34 : 39,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -2,
            height: 1.15,
          ),
        ),
        SizedBox(height: compact ? 10 : 18),
      ],
    );
  }
}

class _FeaturedMovieCard extends StatelessWidget {
  const _FeaturedMovieCard({required this.movie});

  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final imageUrl = movie.backgroundUrl.isNotEmpty
        ? movie.backgroundUrl
        : movie.posterUrl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl.isEmpty)
            const ColoredBox(
              color: AppColors.grey,
              child: Icon(
                Icons.local_movies_outlined,
                color: Colors.white54,
                size: 42,
              ),
            )
          else
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: AppColors.grey,
                child: Icon(
                  Icons.local_movies_outlined,
                  color: Colors.white54,
                  size: 42,
                ),
              ),
            ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xD9000000)],
                stops: [0.43, 1],
              ),
            ),
          ),
          Positioned(
            left: 10,
            right: 10,
            bottom: 12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${movie.year}  •  ★ ${movie.rating.toStringAsFixed(1)}',
                  style: const TextStyle(color: AppColors.white, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionSection extends StatelessWidget {
  const _ActionSection({required this.movies});

  final List<Movie> movies;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 620;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Row(
            children: [
              const Text(
                'Action',
                style: TextStyle(color: AppColors.white, fontSize: 16),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.yellow,
                  padding: EdgeInsets.zero,
                ),
                child: const Text('See More +', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
        ),
        if (movies.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'No action movies found.',
              style: TextStyle(color: Colors.white54),
            ),
          )
        else
          SizedBox(
            height: compact ? 157 : 215,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: movies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) => MoviePosterCard(
                movie: movies[index],
                width: compact ? 86 : 116,
                height: compact ? 120 : 164,
                showTitle: true,
              ),
            ),
          ),
      ],
    );
  }
}

class _LoadingHome extends StatelessWidget {
  const _LoadingHome();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.symmetric(horizontal: 20),
    children: [
      const SizedBox(height: 12),
      const Center(
        child: Text(
          'Available Now',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 14),
      Center(
        child: Container(
          width: 176,
          height: 188,
          decoration: BoxDecoration(
            color: AppColors.grey,
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
      const SizedBox(height: 13),
      const Center(
        child: Text(
          'Watch Now',
          style: TextStyle(
            color: AppColors.white,
            fontSize: 34,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
      const SizedBox(height: 22),
      Row(
        children: List.generate(
          3,
          (_) => Expanded(
            child: Container(
              height: 126,
              margin: const EdgeInsetsDirectional.only(end: 10),
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.wifi_off_rounded, color: Colors.white54, size: 34),
          const SizedBox(height: 12),
          const Text(
            'Could not load movies',
            style: TextStyle(color: AppColors.white, fontSize: 16),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.yellow),
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
