class MovieDto {
  final int? id;
  final String? title;
  final int? year;
  final num? rating;
  final String? mediumCoverImage;
  final String? largeCoverImage;
  final String? backgroundImage;
  final List<String>? genres;

  const MovieDto({
    this.id,
    this.title,
    this.year,
    this.rating,
    this.mediumCoverImage,
    this.largeCoverImage,
    this.backgroundImage,
    this.genres,
  });

  factory MovieDto.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'];
    return MovieDto(
      id: json['id'] as int?,
      title: json['title'] as String?,
      year: json['year'] as int?,
      rating: json['rating'] as num?,
      mediumCoverImage: json['medium_cover_image'] as String?,
      largeCoverImage: json['large_cover_image'] as String?,
      backgroundImage: json['background_image'] as String?,
      genres: rawGenres is List
          ? rawGenres.whereType<String>().toList(growable: false)
          : null,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'title': title,
    'year': year,
    'rating': rating,
    'medium_cover_image': mediumCoverImage,
    'large_cover_image': largeCoverImage,
    'background_image': backgroundImage,
    'genres': genres,
  };
}

class MoviesListResponse {
  final String? status;
  final String? statusMessage;
  final List<MovieDto> movies;

  const MoviesListResponse({
    this.status,
    this.statusMessage,
    required this.movies,
  });

  factory MoviesListResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final rawMovies = data is Map<String, dynamic> ? data['movies'] : null;
    final parsedMovies = rawMovies is List
        ? rawMovies
              .whereType<Map<String, dynamic>>()
              .map(MovieDto.fromJson)
              .toList(growable: false)
        : const <MovieDto>[];

    return MoviesListResponse(
      status: json['status'] as String?,
      statusMessage: json['status_message'] as String?,
      movies: parsedMovies,
    );
  }
}
