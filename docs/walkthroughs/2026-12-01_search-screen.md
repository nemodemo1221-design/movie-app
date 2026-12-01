# Search screen UI

**Date:** 2026-12-01

## Summary

Connected the Search tab to a movie search screen matching the supplied reference: an initially empty search field with a `Search` hint, a two-column poster grid with rating badges, and loading, empty, and error states. Typing a query is debounced and stale responses are ignored.

## Files changed

- `lib/features/home/domain/repository/home_repository.dart`
- `lib/features/home/data/repository/home_repository_impl.dart`
- `lib/features/home/domain/use_case/search_movies_usecase.dart`
- `lib/features/home/presentation/search/view/search_states.dart`
- `lib/features/home/presentation/search/view/search_cubit.dart`
- `lib/features/home/presentation/search/view/search_page.dart`
- `lib/di/injection.dart`
- `lib/navigation/main_screen.dart`
- `docs/walkthroughs/2026-11-29_home-screen.md`
- `docs/walkthroughs/README.md`
- `docs/walkthroughs/2026-12-01_search-screen.md`

## API changes

- Uses `GET https://movies-api.accel.li/api/v2/list_movies.json` through `HomeRemoteDataSource.searchMovies`. The previous YTS host returned a migration notice with a sunset date that has passed; the replacement endpoint was confirmed to return `status: ok` for a Marvel query.

## Widgets

- Reuses the shared `MoviePosterCard`, `MovieNetworkImage`, app colors, and shimmer dependency. Search-specific widgets are private to `SearchPage`; no shared UI widget was added.
- The repository has no `docs/04-theme-and-ui-components.md` or `lib/core/theme/`; the implementation follows existing `AppColors` and screen widget patterns.

## DI and routing

- Registered `SearchMoviesUseCase` and a factory `SearchCubit` in the existing GetIt setup.
- Replaced the Search placeholder at tab index 1. No named route or deep link was added.

## Localization, analytics, platform, and code generation

- This app has no localization or analytics setup. The screen copy follows the English reference.
- No platform or build configuration changes; no code generation required.

## Testing

- `dart format` formatted the changed Dart files; the command then exited because Dart could not update its telemetry session file in the user profile.
- `dart analyze` reported `No issues found`; it then returned the same telemetry file access error.
- Built and installed a Debug APK on the Pixel 9 emulator. The app loaded Home movie posters after the emulator was restarted with working DNS. Before that, the emulator could ping `8.8.8.8` but could not resolve either YTS hostname; the host computer resolved and reached the API successfully.
- No tests were added or run.

## Known limitations / follow-ups

- Movie details are not available yet; selecting a poster shows the existing informational toast pattern.
- The original timeout was caused by DNS resolution failing inside the Android emulator, despite IP connectivity. Restarting that emulator with DNS servers restored hostname resolution.
