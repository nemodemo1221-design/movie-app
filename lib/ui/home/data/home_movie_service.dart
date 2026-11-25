import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../models/movie.dart';

class HomeMovieService {
  static final Uri _endpoint = Uri.https('yts.pw', '/api/v2/list_movies.json');

  Future<List<Movie>> fetchMovies({String? genre}) async {
    final uri = _endpoint.replace(
      queryParameters: {
        'limit': '20',
        'sort_by': genre == null ? 'download_count' : 'rating',
        'minimum_rating': '6',
        if (genre != null) 'genre': genre,
      },
    );
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('Movie service returned ${response.statusCode}.');
      }
      final body = await response.transform(utf8.decoder).join();
      final payload = jsonDecode(body) as Map<String, dynamic>;
      if (payload['status'] != 'ok') {
        throw const FormatException('Movie service could not load movies.');
      }
      final data = payload['data'] as Map<String, dynamic>?;
      final movies = data?['movies'] as List<dynamic>? ?? const [];
      return movies
          .whereType<Map<String, dynamic>>()
          .map(Movie.fromJson)
          .toList(growable: false);
    } on TimeoutException {
      throw const SocketException('The movie request timed out.');
    } finally {
      client.close(force: true);
    }
  }

  Future<({List<Movie> featured, List<Movie> action})> fetchHome() async {
    final results = await Future.wait([
      fetchMovies(),
      fetchMovies(genre: 'action'),
    ]);
    return (featured: results[0], action: results[1]);
  }
}
