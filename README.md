# NammaWorld Young Explorers

Little Voices. Big Discoveries.

A Flutter Web project for a Tamil-first collaborative discovery experience for
children aged 8–13. The repository currently contains the Phase 1 application
foundation; later product flows are not implemented yet.

## Run locally

Prerequisites: Flutter stable with web support and Google Chrome.

```shell
flutter pub get
flutter run -d chrome
```

To verify the project:

```shell
flutter analyze
flutter test
flutter build web
```

## Project structure

- `lib/app/` — application root and top-level configuration
- `lib/core/theme/` — shared application theme
- `lib/features/` — feature-oriented UI modules
- `test/` — Flutter widget tests
- `web/` — Flutter Web entry point and metadata

The foundation uses Flutter SDK capabilities and the Material UI package. No
external service credentials are required.
