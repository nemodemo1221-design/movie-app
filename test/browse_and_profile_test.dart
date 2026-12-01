import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:movie_app/cubits/app_cubits.dart';
import 'package:movie_app/cubits/browse_cubit.dart';
import 'package:movie_app/cubits/browse_state.dart';
import 'package:movie_app/cubits/movie_details_cubit.dart';
import 'package:movie_app/cubits/movie_details_state.dart';
import 'package:movie_app/cubits/profile_cubit.dart';
import 'package:movie_app/main.dart';
import 'package:movie_app/models/movie_model.dart';
import 'package:movie_app/repositories/history_repository.dart';
import 'package:movie_app/repositories/movie_repository.dart';
import 'package:movie_app/screens/browse/browse_screen.dart';
import 'package:movie_app/screens/movie_details/movie_details_screen.dart';
import 'package:movie_app/screens/onboarding/onboarding_screen.dart';
import 'package:movie_app/screens/profile/profile_screen.dart';
import 'package:movie_app/screens/profile/update_profile_screen.dart';
import 'package:movie_app/services/yts_api_service.dart';

void main() {
  final allSampleMovies = [
    {
      'id': 1,
      'title': 'Black Widow',
      'year': 2021,
      'rating': 7.7,
      'runtime': 134,
      'genres': ['Action', 'Adventure'],
      'summary': 'Natasha Romanoff confronts the darker parts of her ledger.',
      'language': 'en',
      'medium_cover_image': '',
      'large_cover_image': '',
    },
    {
      'id': 2,
      'title': 'Joker',
      'year': 2019,
      'rating': 8.4,
      'runtime': 122,
      'genres': ['Crime', 'Drama'],
      'summary': 'A failed comedian descends into madness.',
      'language': 'en',
      'medium_cover_image': '',
      'large_cover_image': '',
    },
    {
      'id': 3,
      'title': 'Free Guy',
      'year': 2021,
      'rating': 7.1,
      'runtime': 115,
      'genres': ['Action', 'Comedy'],
      'summary': 'A bank teller discovers he is an NPC in a video game.',
      'language': 'en',
      'medium_cover_image': '',
      'large_cover_image': '',
    },
  ];

  String buildMoviesResponse({
    String? genre,
    int page = 1,
    int movieCount = 3,
    int limit = 50,
    List<Map<String, dynamic>>? overrideMovies,
  }) {
    final source = overrideMovies ?? allSampleMovies;
    final filtered = genre == null || genre.isEmpty
        ? source
        : source
              .where((m) => (m['genres'] as List).contains(genre))
              .toList();
    return jsonEncode({
      'status': 'ok',
      'status_message': 'Query was successful',
      'data': {
        'movie_count': movieCount,
        'limit': limit,
        'page_number': page,
        'movies': filtered,
      },
    });
  }

  final samplePayload = buildMoviesResponse();

  group('YtsApiService', () {
    test('parses movies from /v2/list_movies.json', () async {
      final client = MockClient((request) async {
        expect(request.url.path, '/api/v2/list_movies.json');
        expect(request.url.queryParameters['limit'], '50');
        return http.Response(samplePayload, 200);
      });

      final service = YtsApiService(client: client);
      final movies = await service.getMovies();

      expect(movies, hasLength(3));
      expect(movies.first.title, 'Black Widow');
      expect(movies.first.rating, 7.7);
      expect(movies.first.genres, ['Action', 'Adventure']);
    });

    test('throws YtsApiException on non-200 status', () async {
      final client = MockClient((_) async => http.Response('Error', 500));
      final service = YtsApiService(client: client);

      expect(
        () => service.getMovies(),
        throwsA(isA<YtsApiException>()),
      );
    });
  });

  group('BrowseCubit', () {
    test('loads movies, extracts dynamic genres starting with All, and filters via API',
        () async {
      final client = MockClient((request) async {
        final genre = request.url.queryParameters['genre'];
        return http.Response(buildMoviesResponse(genre: genre), 200);
      });
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: client),
      );
      final cubit = BrowseCubit(repository: repository);

      await cubit.fetchMovies();

      expect(cubit.state, isA<BrowseLoaded>());
      final loaded = cubit.state as BrowseLoaded;
      expect(
        loaded.genres,
        ['All', 'Action', 'Adventure', 'Comedy', 'Crime', 'Drama'],
      );
      expect(loaded.selectedGenre, 'All');
      expect(loaded.filteredMovies, hasLength(3));

      await cubit.selectGenre('Action');
      final actionState = cubit.state as BrowseLoaded;
      expect(actionState.selectedGenre, 'Action');
      expect(
        actionState.filteredMovies.map((m) => m.title),
        ['Black Widow', 'Free Guy'],
      );

      await cubit.selectGenre('Drama');
      final dramaState = cubit.state as BrowseLoaded;
      expect(dramaState.filteredMovies.map((m) => m.title), ['Joker']);

      await cubit.selectGenre('All');
      final allState = cubit.state as BrowseLoaded;
      expect(allState.filteredMovies, hasLength(3));

      await cubit.close();
    });

    test('paginates with loadMoreMovies and deduplicates across pages',
        () async {
      final client = MockClient((request) async {
        final page = int.parse(request.url.queryParameters['page'] ?? '1');
        if (page == 1) {
          return http.Response(
            buildMoviesResponse(
              page: 1,
              movieCount: 60,
              limit: 50,
              overrideMovies: [allSampleMovies[0], allSampleMovies[1]],
            ),
            200,
          );
        }
        return http.Response(
          buildMoviesResponse(
            page: 2,
            movieCount: 60,
            limit: 50,
            overrideMovies: [allSampleMovies[1], allSampleMovies[2]],
          ),
          200,
        );
      });
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: client),
      );
      final cubit = BrowseCubit(repository: repository);

      await cubit.fetchMovies();
      final page1 = cubit.state as BrowseLoaded;
      expect(page1.hasMore, isTrue);
      expect(page1.filteredMovies.map((m) => m.id), [1, 2]);

      await cubit.loadMoreMovies();
      final page2 = cubit.state as BrowseLoaded;
      expect(page2.currentPage, 2);
      expect(page2.hasMore, isFalse);
      expect(page2.filteredMovies.map((m) => m.id), [1, 2, 3]);

      await cubit.close();
    });

    test('emits BrowseError when repository fails', () async {
      final client = MockClient((_) async => http.Response('Oops', 503));
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: client),
      );
      final cubit = BrowseCubit(repository: repository);

      await cubit.fetchMovies();

      expect(cubit.state, isA<BrowseError>());
      await cubit.close();
    });
  });

  group('BrowseScreen widget', () {
    testWidgets('displays dynamic genre tabs and filters movie grid',
        (tester) async {
      final client = MockClient((request) async {
        final genre = request.url.queryParameters['genre'];
        return http.Response(buildMoviesResponse(genre: genre), 200);
      });
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: client),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BrowseScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('Black Widow'), findsWidgets);
      expect(find.text('Joker'), findsWidgets);

      final genreListScrollable = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Drama'),
        150,
        scrollable: genreListScrollable,
      );
      await tester.pumpAndSettle();
      expect(find.text('Drama'), findsOneWidget);

      await tester.tap(find.text('Drama'));
      await tester.pumpAndSettle();

      expect(find.text('Joker'), findsWidgets);
      expect(find.text('Black Widow'), findsNothing);
      expect(find.text('Free Guy'), findsNothing);

      await tester.tap(find.text('Comedy'));
      await tester.pumpAndSettle();

      expect(find.text('Free Guy'), findsWidgets);
      expect(find.text('Joker'), findsNothing);
    });

    testWidgets('displays error view and retries on tap', (tester) async {
      var shouldFail = true;
      final client = MockClient((_) async {
        if (shouldFail) {
          return http.Response('Server error', 500);
        }
        return http.Response(samplePayload, 200);
      });
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: client),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BrowseScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('All'), findsOneWidget);
      expect(find.text('Black Widow'), findsWidgets);
    });
  });

  group('ProfileScreen widget', () {
    testWidgets('starts with empty Watch List and empty History by default',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ProfileScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Watch List'), findsOneWidget);
      expect(find.text('Wish List'), findsOneWidget);
      expect(find.text('History'), findsNWidgets(2));
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
      expect(find.byType(GridView), findsNothing);

      await tester.tap(
        find.descendant(
          of: find.byType(TabBar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsNothing);
    });
  });

  test('MovieModel.fromJson handles missing optional fields safely', () {
    final movie = MovieModel.fromJson({'id': 42, 'title': 'Sample'});
    expect(movie.id, 42);
    expect(movie.title, 'Sample');
    expect(movie.year, 0);
    expect(movie.rating, 0.0);
    expect(movie.genres, isEmpty);
    expect(movie.posterUrl, '');
  });

  testWidgets('MyApp boots initialRoute /onboarding without route errors',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(OnBoarddingScreen), findsOneWidget);
  });

  group('MovieDetailsCubit and MovieDetailsScreen', () {
    final detailsPayload = jsonEncode({
      'status': 'ok',
      'status_message': 'Query was successful',
      'data': {
        'movie': {
          'id': 1,
          'title': 'Doctor Strange in the Multiverse of Madness',
          'year': 2022,
          'rating': 7.6,
          'runtime': 90,
          'like_count': 15,
          'genres': ['Action', 'Sci-Fi', 'Adventure'],
          'description_full': 'Doctor Strange opens up the multiverse.',
          'yt_trailer_code': 'aWzlQ2N6qqg',
          'medium_cover_image': '',
          'large_cover_image': '',
          'large_screenshot_image1': '',
          'cast': [
            {
              'name': 'Elizabeth Olsen',
              'character_name': 'Wanda Maximoff',
              'url_small_image': '',
            },
          ],
        },
      },
    });

    final suggestionsPayload = jsonEncode({
      'status': 'ok',
      'status_message': 'Query was successful',
      'data': {
        'movies': [
          {
            'id': 10,
            'title': 'Black Widow',
            'year': 2021,
            'rating': 7.7,
            'genres': ['Action'],
          },
        ],
      },
    });

    MockClient buildDetailsClient() {
      return MockClient((request) async {
        if (request.url.path.endsWith('list_movies.json')) {
          return http.Response(samplePayload, 200);
        }
        if (request.url.path.endsWith('movie_details.json')) {
          return http.Response(detailsPayload, 200);
        }
        if (request.url.path.endsWith('movie_suggestions.json')) {
          return http.Response(suggestionsPayload, 200);
        }
        return http.Response('Not found', 404);
      });
    }

    test('MovieDetailsCubit fetches details, cast, and toggles bookmark',
        () async {
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: buildDetailsClient()),
      );
      final cubit = MovieDetailsCubit(repository: repository);

      await cubit.fetchMovieDetails(1);

      expect(cubit.state, isA<MovieDetailsLoaded>());
      final loaded = cubit.state as MovieDetailsLoaded;
      expect(
        loaded.details.movie.title,
        'Doctor Strange in the Multiverse of Madness',
      );
      expect(loaded.details.likeCount, 15);
      expect(loaded.details.movie.runtime, 90);
      expect(loaded.details.cast.first.name, 'Elizabeth Olsen');
      expect(loaded.details.similarMovies.first.title, 'Black Widow');
      expect(loaded.isBookmarked, isFalse);

      cubit.toggleBookmark();
      expect((cubit.state as MovieDetailsLoaded).isBookmarked, isTrue);

      await cubit.close();
    });

    testWidgets('tapping a movie in BrowseScreen opens MovieDetailsScreen',
        (tester) async {
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: buildDetailsClient()),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: BrowseScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Black Widow').first);
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailsScreen), findsOneWidget);
      expect(
        find.text('Doctor Strange in the Multiverse of Madness'),
        findsOneWidget,
      );
      expect(find.text('Watch'), findsOneWidget);
      expect(find.text('15'), findsOneWidget);
      expect(find.text('90'), findsOneWidget);
      expect(find.text('7.6'), findsOneWidget);
      expect(find.text('Similar'), findsOneWidget);
      expect(find.text('Summary'), findsOneWidget);
      expect(find.text('Cast'), findsOneWidget);
      expect(find.text('Name : Elizabeth Olsen'), findsOneWidget);
      expect(find.text('Genres'), findsOneWidget);
    });

    testWidgets('omits sections when movie details lack optional information',
        (tester) async {
      final minimalPayload = jsonEncode({
        'status': 'ok',
        'data': {
          'movie': {
            'id': 99,
            'title': 'Minimal Movie',
            'year': 0,
            'rating': 0,
            'runtime': 0,
            'genres': [],
          },
        },
      });

      final client = MockClient((request) async {
        if (request.url.path.endsWith('movie_details.json')) {
          return http.Response(minimalPayload, 200);
        }
        return http.Response(
          jsonEncode({'status': 'ok', 'data': {'movies': []}}),
          200,
        );
      });

      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: client),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MovieDetailsScreen(movieId: 99, repository: repository),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Minimal Movie'), findsOneWidget);
      expect(find.text('Watch'), findsOneWidget);
      expect(find.text('Screen Shots'), findsNothing);
      expect(find.text('Similar'), findsNothing);
      expect(find.text('Summary'), findsNothing);
      expect(find.text('Cast'), findsNothing);
      expect(find.text('Genres'), findsNothing);
      expect(find.byIcon(Icons.favorite), findsNothing);
      expect(find.byIcon(Icons.watch_later), findsNothing);
      expect(find.byIcon(Icons.star_rounded), findsNothing);
    });

    testWidgets(
        'tapping top-right bookmark toggles Watch List and tapping Watch adds to History',
        (tester) async {
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: buildDetailsClient()),
      );
      final profileCubit = ProfileCubit(
        historyRepository: const _EmptyHistoryRepository(),
      );

      await tester.pumpWidget(
        AppCubits.initialize(
          historyRepository: const _EmptyHistoryRepository(),
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MovieDetailsScreen(
                              movieId: 1,
                              repository: repository,
                            ),
                          ),
                        );
                      },
                      child: const Text('Open Details'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Details'));
      await tester.pumpAndSettle();

      final activeContext = tester.element(find.byType(MovieDetailsScreen));
      final activeProfile = AppCubits.maybeProfile(activeContext)!;
      expect(activeProfile.state.wishListMovies, isEmpty);
      expect(activeProfile.state.historyMovies, isEmpty);

      // Tap top-right Watchlist icon to add
      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pumpAndSettle();
      expect(activeProfile.state.wishListMovies.map((m) => m.id), [1]);

      // Tap top-right Watchlist icon again to remove
      await tester.tap(find.byIcon(Icons.bookmark_rounded));
      await tester.pumpAndSettle();
      expect(activeProfile.state.wishListMovies, isEmpty);

      // Tap Watch button to add to History
      await tester.tap(find.text('Watch'));
      await tester.pumpAndSettle();
      expect(activeProfile.state.historyMovies.map((m) => m.id), [1]);

      await profileCubit.close();
    });

    testWidgets(
        'tapping Watch adds movie to Profile History and tapping it opens MovieDetailsScreen',
        (tester) async {
      final repository = YtsMovieRepository(
        apiService: YtsApiService(client: buildDetailsClient()),
      );

      await tester.pumpWidget(
        AppCubits.initialize(
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Column(
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MovieDetailsScreen(
                                movieId: 1,
                                repository: repository,
                              ),
                            ),
                          );
                        },
                        child: const Text('Open Details'),
                      ),
                      Expanded(
                        child: ProfileScreen(
                          movieRepository: repository,
                          showBottomNavBar: false,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open movie details and tap Watch
      await tester.tap(find.text('Open Details'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Watch'));
      await tester.pumpAndSettle();

      // Return to ProfileScreen and switch to History tab
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(TabBar),
          matching: find.text('History'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsOneWidget);
      await tester.tap(find.byIcon(Icons.star_rounded).first);
      await tester.pumpAndSettle();

      expect(find.byType(MovieDetailsScreen), findsOneWidget);
    });

    testWidgets(
        'UpdateProfileScreen updates profile without hanging and shows success popup message',
        (tester) async {
      await tester.pumpWidget(
        AppCubits.initialize(
          child: const MaterialApp(
            home: ProfileScreen(showBottomNavBar: false),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit Profile'));
      await tester.pumpAndSettle();

      expect(find.byType(UpdateProfileScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, 'Adham Hany');
      await tester.tap(find.text('Update Data'));
      await tester.pumpAndSettle();

      expect(find.byType(UpdateProfileScreen), findsNothing);
      expect(find.text('Adham Hany'), findsOneWidget);
      expect(find.text('Profile updated successfully'), findsOneWidget);
    });
  });
}

class _EmptyHistoryRepository implements HistoryRepository {
  const _EmptyHistoryRepository();

  @override
  List<MovieModel> getHistoryMovies() => const [];
}
