import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:movie_app/models/movie_details_model.dart';
import 'package:movie_app/models/movie_model.dart';

/// Exception thrown when a YTS API request fails.
class YtsApiException implements Exception {
  final String message;

  const YtsApiException(this.message);

  @override
  String toString() => message;
}

/// Service responsible for fetching movie data from the YTS API.
class YtsApiService {
  static const List<String> _baseUrls = [
    'https://yts.mx/api/v2',
    'https://yts.lt/api/v2',
    'https://yts.bz/api/v2',
  ];
  static const Duration _timeout = Duration(seconds: 12);

  final http.Client _client;

  YtsApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetches a paginated list of movies from `/v2/list_movies.json`.
  Future<MoviesPage> getMoviesPage({
    int limit = 50,
    int page = 1,
    String? genre,
  }) async {
    final data = await _getJsonFromMirrors(
      'list_movies.json',
      queryParameters: {
        'limit': '$limit',
        'page': '$page',
        if (genre != null && genre.isNotEmpty && genre != 'All') 'genre': genre,
      },
    );

    final rawMovies = data['movies'];
    final movies = rawMovies is List
        ? rawMovies
              .whereType<Map<String, dynamic>>()
              .map(MovieModel.fromJson)
              .toList()
        : const <MovieModel>[];

    return MoviesPage(
      movies: movies,
      currentPage: (data['page_number'] as num?)?.toInt() ?? page,
      totalCount: (data['movie_count'] as num?)?.toInt() ?? 0,
      limit: (data['limit'] as num?)?.toInt() ?? limit,
    );
  }

  /// Fetches movies from `/v2/list_movies.json`, falling back across YTS mirrors.
  Future<List<MovieModel>> getMovies({
    int limit = 50,
    int page = 1,
    String? genre,
  }) async {
    final result = await getMoviesPage(
      limit: limit,
      page: page,
      genre: genre,
    );
    return result.movies;
  }

  /// Fetches full movie details (with screenshots and cast) from `/v2/movie_details.json`.
  Future<MovieDetailsModel> getMovieDetails(int movieId) async {
    final data = await _getJsonFromMirrors(
      'movie_details.json',
      queryParameters: {
        'movie_id': '$movieId',
        'with_images': 'true',
        'with_cast': 'true',
      },
    );

    final rawMovie = data['movie'];
    if (rawMovie is! Map<String, dynamic>) {
      throw const YtsApiException('Movie details were not found.');
    }

    return MovieDetailsModel.fromJson(rawMovie);
  }

  /// Fetches similar movies from `/v2/movie_suggestions.json`.
  Future<List<MovieModel>> getMovieSuggestions(int movieId) async {
    final data = await _getJsonFromMirrors(
      'movie_suggestions.json',
      queryParameters: {'movie_id': '$movieId'},
    );

    final rawMovies = data['movies'];
    if (rawMovies is! List) {
      return const [];
    }

    return rawMovies
        .whereType<Map<String, dynamic>>()
        .map(MovieModel.fromJson)
        .toList();
  }

  Future<Map<String, dynamic>> _getJsonFromMirrors(
    String endpoint, {
    required Map<String, String> queryParameters,
  }) async {
    YtsApiException? lastError;
    for (final baseUrl in _baseUrls) {
      try {
        return await _fetchDataMap(baseUrl, endpoint, queryParameters);
      } on YtsApiException catch (error) {
        lastError = error;
      }
    }

    throw lastError ??
        const YtsApiException(
          'Unable to reach YTS API. Please check your internet connection.',
        );
  }

  Future<Map<String, dynamic>> _fetchDataMap(
    String baseUrl,
    String endpoint,
    Map<String, String> queryParameters,
  ) async {
    final uri = Uri.parse('$baseUrl/$endpoint').replace(
      queryParameters: queryParameters,
    );

    try {
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw YtsApiException(
          'Server returned status ${response.statusCode}. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const YtsApiException('Unexpected response format from server.');
      }

      if (decoded['status'] != 'ok') {
        final serverMessage = decoded['status_message']?.toString();
        throw YtsApiException(
          (serverMessage != null && serverMessage.isNotEmpty)
              ? serverMessage
              : 'Failed to load movies.',
        );
      }

      final data = decoded['data'];
      if (data is! Map<String, dynamic>) {
        return const {};
      }
      return data;
    } on TimeoutException {
      throw const YtsApiException(
        'Request timed out. Please check your connection and try again.',
      );
    } on SocketException {
      throw const YtsApiException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException {
      throw const YtsApiException(
        'Network error while connecting to YTS. Please try again.',
      );
    } on FormatException {
      throw const YtsApiException('Failed to parse movie data from server.');
    } on YtsApiException {
      rethrow;
    } catch (_) {
      throw const YtsApiException(
        'Something went wrong while loading movies. Please try again.',
      );
    }
  }
}
