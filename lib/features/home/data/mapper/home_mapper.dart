import '../../domain/entities/movie_entity.dart';
import '../model/movie_dto.dart';

class HomeMapper {
  const HomeMapper();

  MovieEntity toEntity(MovieDto dto) {
    final poster = _pickFirstNonEmpty([
      dto.largeCoverImage,
      dto.mediumCoverImage,
    ]);
    final background = _pickFirstNonEmpty([
      dto.backgroundImage,
      dto.largeCoverImage,
      dto.mediumCoverImage,
    ]);
    return MovieEntity(
      id: dto.id ?? 0,
      title: (dto.title ?? '').trim().isEmpty ? 'Untitled' : dto.title!.trim(),
      year: dto.year ?? 0,
      rating: (dto.rating ?? 0).toDouble(),
      posterUrl: poster,
      backgroundUrl: background,
      genres: List<String>.unmodifiable(dto.genres ?? const <String>[]),
    );
  }

  List<MovieEntity> toEntityList(List<MovieDto> dtos) {
    return dtos.map(toEntity).toList(growable: false);
  }

  String _pickFirstNonEmpty(List<String?> candidates) {
    for (final candidate in candidates) {
      if (candidate != null && candidate.trim().isNotEmpty) {
        return candidate.trim();
      }
    }
    return '';
  }
}
