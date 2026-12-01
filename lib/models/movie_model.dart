/// Represents a movie item returned by the YTS API or used in local lists.
class MovieModel {
  final int id;
  final String title;
  final int year;
  final double rating;
  final int runtime;
  final List<String> genres;
  final String summary;
  final String language;
  final String smallCoverImage;
  final String mediumCoverImage;
  final String largeCoverImage;
  final String localPosterAsset;

  const MovieModel({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    this.runtime = 0,
    this.genres = const [],
    this.summary = '',
    this.language = '',
    this.smallCoverImage = '',
    this.mediumCoverImage = '',
    this.largeCoverImage = '',
    this.localPosterAsset = '',
  });

  /// Returns the highest-resolution available poster URL.
  String get posterUrl {
    if (largeCoverImage.isNotEmpty) return largeCoverImage;
    if (mediumCoverImage.isNotEmpty) return mediumCoverImage;
    return smallCoverImage;
  }

  /// Parses a movie JSON object from the YTS `/v2/list_movies.json` endpoint.
  factory MovieModel.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'];
    final parsedGenres = rawGenres is List
        ? rawGenres
              .map((item) => item?.toString().trim() ?? '')
              .where((genre) => genre.isNotEmpty)
              .toList()
        : <String>[];

    final rawSummary = (json['summary'] ?? json['description_full'] ?? '')
        .toString()
        .trim();

    return MovieModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? json['title_english'] ?? 'Untitled').toString(),
      year: (json['year'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      runtime: (json['runtime'] as num?)?.toInt() ?? 0,
      genres: parsedGenres,
      summary: rawSummary,
      language: (json['language'] ?? '').toString(),
      smallCoverImage: (json['small_cover_image'] ?? '').toString(),
      mediumCoverImage: (json['medium_cover_image'] ?? '').toString(),
      largeCoverImage: (json['large_cover_image'] ?? '').toString(),
      localPosterAsset: (json['local_poster_asset'] ?? '').toString(),
    );
  }

  /// Serializes this movie for Firestore persistence (Watch List and History).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'rating': rating,
      'runtime': runtime,
      'genres': genres,
      'summary': summary,
      'language': language,
      'small_cover_image': smallCoverImage,
      'medium_cover_image': mediumCoverImage,
      'large_cover_image': largeCoverImage,
      'local_poster_asset': localPosterAsset,
    };
  }
}

/// Represents a paginated page of movies returned by the YTS API.
class MoviesPage {
  final List<MovieModel> movies;
  final int currentPage;
  final int totalCount;
  final int limit;

  const MoviesPage({
    required this.movies,
    required this.currentPage,
    required this.totalCount,
    required this.limit,
  });

  bool get hasMore {
    if (movies.isEmpty) return false;
    if (totalCount > 0) {
      return (currentPage * limit) < totalCount;
    }
    return movies.length >= limit;
  }
}
