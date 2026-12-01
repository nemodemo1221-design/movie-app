class MovieEntity {
  final int id;
  final String title;
  final int year;
  final double rating;
  final String posterUrl;
  final String backgroundUrl;
  final List<String> genres;

  const MovieEntity({
    required this.id,
    required this.title,
    required this.year,
    required this.rating,
    required this.posterUrl,
    required this.backgroundUrl,
    required this.genres,
  });
}

class HomeFeedEntity {
  final List<MovieEntity> featured;
  final List<MovieEntity> genreMovies;
  final String genreTitle;

  const HomeFeedEntity({
    required this.featured,
    required this.genreMovies,
    required this.genreTitle,
  });
}
