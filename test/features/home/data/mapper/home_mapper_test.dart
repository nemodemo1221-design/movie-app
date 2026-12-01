import 'package:flutter_test/flutter_test.dart';
import 'package:movie_app/features/home/data/mapper/home_mapper.dart';
import 'package:movie_app/features/home/data/model/movie_dto.dart';

void main() {
  const mapper = HomeMapper();

  group('HomeMapper', () {
    test('toEntity_mapsFieldsAndPrefersLargePoster', () {
      const dto = MovieDto(
        id: 1917,
        title: '  1917  ',
        year: 2019,
        rating: 8.2,
        mediumCoverImage: 'https://example.com/medium.jpg',
        largeCoverImage: 'https://example.com/large.jpg',
        backgroundImage: 'https://example.com/bg.jpg',
        genres: ['Action', 'Drama'],
      );

      final entity = mapper.toEntity(dto);

      expect(entity.id, 1917);
      expect(entity.title, '1917');
      expect(entity.year, 2019);
      expect(entity.rating, 8.2);
      expect(entity.posterUrl, 'https://example.com/large.jpg');
      expect(entity.backgroundUrl, 'https://example.com/bg.jpg');
      expect(entity.genres, ['Action', 'Drama']);
    });

    test('toEntity_fallsBackSafelyWhenFieldsMissing', () {
      const dto = MovieDto(mediumCoverImage: 'https://example.com/medium.jpg');

      final entity = mapper.toEntity(dto);

      expect(entity.id, 0);
      expect(entity.title, 'Untitled');
      expect(entity.year, 0);
      expect(entity.rating, 0.0);
      expect(entity.posterUrl, 'https://example.com/medium.jpg');
      expect(entity.backgroundUrl, 'https://example.com/medium.jpg');
      expect(entity.genres, isEmpty);
    });
  });
}
