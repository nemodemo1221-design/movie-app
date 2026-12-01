# Home screen (Clean Architecture + Cubit)

**Date:** 2026-11-29

## Summary

Implemented the Home screen UI and Clean Architecture stack inside `movie-app-new` and wired it into `MainScreen` at tab index `0` (`Home`). The screen displays the atmospheric backdrop of the active featured movie, the `"Available Now"` and `"Watch Now"` script headlines, a scaled 3-card featured carousel with top-start rating pills, and a rotating genre poster row (`Action` -> `Drama` -> `Comedy` -> `Adventure` -> `Sci-Fi` -> `Thriller` -> ...) that automatically switches genre whenever the user navigates away and returns to Home, backed by `HomeCubit` (`BaseCubit`), `GetHomeMoviesUseCase`, `GetMoviesByGenreUseCase`, `HomeRepositoryImpl`, `HomeRemoteDataSourceImpl` (`Dio`), `HomeMapper`, `HomeShimmer`, and `HomeErrorView`.

## Files changed

- `pubspec.yaml`
- `lib/core/base/base_cubit.dart`
- `lib/core/services/toaster.dart`
- `lib/core/widgets/movie_network_image.dart`
- `lib/network/api_result.dart`
- `lib/network/dio_module.dart`
- `lib/network/error_parser.dart`
- `lib/network/errors.dart`
- `lib/network/resources.dart`
- `lib/network/safe_call.dart`
- `lib/di/injection.dart`
- `lib/features/home/domain/entities/movie_entity.dart`
- `lib/features/home/domain/repository/home_repository.dart`
- `lib/features/home/domain/use_case/get_home_movies_usecase.dart`
- `lib/features/home/data/model/movie_dto.dart`
- `lib/features/home/data/mapper/home_mapper.dart`
- `lib/features/home/data/datasource/remote/home_remote_data_source.dart`
- `lib/features/home/data/repository/home_repository_impl.dart`
- `lib/features/home/presentation/home/view/home_states.dart`
- `lib/features/home/presentation/home/view/home_cubit.dart`
- `lib/features/home/presentation/home/view/home_page.dart`
- `lib/features/home/presentation/home/widgets/featured_carousel.dart`
- `lib/features/home/presentation/home/widgets/genre_movies_section.dart`
- `lib/features/home/presentation/home/widgets/home_error_view.dart`
- `lib/features/home/presentation/home/widgets/home_hero_section.dart`
- `lib/features/home/presentation/home/widgets/home_shimmer.dart`
- `lib/features/home/presentation/home/widgets/movie_poster_card.dart`
- `lib/navigation/main_screen.dart`
- `lib/routes_manager.dart`
- `lib/main.dart`
- `test/widget_test.dart`
- `test/features/home/data/mapper/home_mapper_test.dart`
- `test/features/home/data/repository/home_repository_impl_test.dart`
- `test/features/home/domain/use_case/get_home_movies_usecase_test.dart`
- `test/features/home/presentation/home/view/home_cubit_test.dart`
- `test/features/home/presentation/home/view/home_page_test.dart`
- `docs/walkthroughs/2026-11-29_home-screen.md`
- `docs/walkthroughs/README.md`

## API changes

- GET `https://yts.pw/api/v2/list_movies.json` via `Dio` (`limit`, `sort_by`, `minimum_rating`, optional `genre=action`).
- No Postman collection exists in this repository.

## Widgets

- Shared primitive: `MovieNetworkImage` (`lib/core/widgets/movie_network_image.dart`) wrapping `CachedNetworkImage` with `Shimmer` placeholder and fallback icon.
- Screen-local widgets under `lib/features/home/presentation/home/widgets/`: `HomeHeroSection`, `FeaturedCarousel`, `GenreMoviesSection`, `MoviePosterCard`, `HomeShimmer`, `HomeErrorView`.

## DI & Routing

- Registered `Toaster`, `Dio`, `HomeMapper`, `HomeRemoteDataSource`, `HomeRepository`, `GetHomeMoviesUseCase`, and `HomeCubit` in `lib/di/injection.dart` (`configureDependencies()`).
- Wired `HomePage` into `MainScreen` (index `0`) with `See More` switching to the `Explore` tab (index `2`), and registered `RoutesManager.home = '/home'` as `RoutesManager.initialRoute`.

## Localization, Analytics, Platform & Code Generation

- Localization (`easy_localization`), analytics, and `build_runner` code generation are not configured in this repository; UI copy matches the English design mock.

## Testing

- Unit, repository, `bloc_test`, and widget tests added under `test/features/home/` plus updated `test/widget_test.dart`.

## Known limitations / follow-ups

- Explore remains a placeholder. Search is implemented in `lib/features/home/presentation/search/view/`; tapping a movie poster still shows an informational toast via `Toaster` until a movie-details screen is added.
