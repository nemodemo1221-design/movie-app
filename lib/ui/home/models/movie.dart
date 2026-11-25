class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.posterUrl,
    required this.backgroundUrl,
    required this.genres,
  });

  final int id;
  final String title;
  final int year;
  final double rating;
  final String posterUrl;
  final String backgroundUrl;
  final List<String> genres;

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int? ?? 0,
      title: json['title'] as String? ?? 'Untitled',
      year: json['year'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      posterUrl: json['medium_cover_image'] as String? ?? '',
      backgroundUrl: json['background_image'] as String? ?? '',
      genres: (json['genres'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(),
    );
  }
}
