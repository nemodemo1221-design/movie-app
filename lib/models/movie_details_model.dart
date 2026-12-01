import 'package:movie_app/models/movie_model.dart';

/// Represents an actor entry returned by YTS `movie_details.json`.
class CastMember {
  final String name;
  final String characterName;
  final String imageUrl;

  const CastMember({
    required this.name,
    required this.characterName,
    this.imageUrl = '',
  });

  factory CastMember.fromJson(Map<String, dynamic> json) {
    return CastMember(
      name: (json['name'] ?? '').toString().trim(),
      characterName: (json['character_name'] ?? '').toString().trim(),
      imageUrl: (json['url_small_image'] ?? '').toString().trim(),
    );
  }
}

/// Full details payload for a movie including screenshots, cast, and similar movies.
class MovieDetailsModel {
  final MovieModel movie;
  final int? likeCount;
  final String backgroundImage;
  final String trailerCode;
  final List<String> screenshots;
  final List<CastMember> cast;
  final List<MovieModel> similarMovies;

  const MovieDetailsModel({
    required this.movie,
    this.likeCount,
    this.backgroundImage = '',
    this.trailerCode = '',
    this.screenshots = const [],
    this.cast = const [],
    this.similarMovies = const [],
  });

  String get heroImageUrl {
    if (movie.posterUrl.isNotEmpty) return movie.posterUrl;
    return backgroundImage;
  }

  factory MovieDetailsModel.fromJson(
    Map<String, dynamic> json, {
    List<MovieModel> similarMovies = const [],
  }) {
    final screenshots = <String>[
      for (var i = 1; i <= 3; i++)
        ..._pickScreenshot(
          json['large_screenshot_image$i'],
          json['medium_screenshot_image$i'],
        ),
    ];

    final rawCast = json['cast'];
    final cast = rawCast is List
        ? rawCast
              .whereType<Map<String, dynamic>>()
              .map(CastMember.fromJson)
              .where((member) => member.name.isNotEmpty)
              .toList()
        : <CastMember>[];

    return MovieDetailsModel(
      movie: MovieModel.fromJson(json),
      likeCount: (json['like_count'] as num?)?.toInt(),
      backgroundImage: (json['background_image_original'] ??
              json['background_image'] ??
              '')
          .toString()
          .trim(),
      trailerCode: (json['yt_trailer_code'] ?? '').toString().trim(),
      screenshots: screenshots,
      cast: cast,
      similarMovies: similarMovies,
    );
  }

  static List<String> _pickScreenshot(dynamic largeUrl, dynamic mediumUrl) {
    final large = (largeUrl ?? '').toString().trim();
    if (large.isNotEmpty) return [large];
    final medium = (mediumUrl ?? '').toString().trim();
    if (medium.isNotEmpty) return [medium];
    return const [];
  }
}
