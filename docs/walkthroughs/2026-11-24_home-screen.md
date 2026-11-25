# Home screen

**Date:** 2026-11-24

## Summary

Added a dark, poster-first Home screen inspired by the supplied reference. The screen loads featured and Action movies from the YTS list-movies API, with loading, error/retry, and empty states. Movie posters and ratings are rendered from the API response.

## Files changed

- `lib/routes_manager.dart`
- `lib/ui/home/data/home_movie_service.dart`
- `lib/ui/home/models/movie.dart`
- `lib/ui/home/screens/home_screen.dart`
- `lib/ui/home/widgets/home_bottom_nav.dart`
- `lib/ui/home/widgets/movie_poster_card.dart`
- `android/app/src/main/AndroidManifest.xml`
- `docs/walkthroughs/README.md`
- `docs/walkthroughs/2026-11-24_home-screen.md`

## API changes

- GET `https://yts.pw/api/v2/list_movies.json` with `limit`, `sort_by`, and `minimum_rating` parameters.
- The Action row adds the `genre=action` filter.
- No Postman collection exists in this repository.

## Widgets

- Added screen-local featured carousel, Action movie row, poster card, bottom navigation, loading state, and retry state.
- No shared UI catalogue exists in this repository.

## DI, routing, localization, analytics, platform, and code generation

- No DI framework, localization setup, analytics events, or code generation is present in this project.
- Replaced the Home placeholder route with `HomeScreen`; no route was added.
- Added Android `INTERNET` permission to support the API and poster requests. No iOS native change was needed.

## Testing

- Not run.

## Known limitations / follow-ups

- Search, watchlist, and profile bottom-navigation destinations are visual placeholders; only the Home destination is implemented.
- `CLAUDE-2.md` describes another application and references documentation and a legacy repository that are absent here. Its project-specific walkthrough requirements could not be followed literally.
