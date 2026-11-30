# NammaWorld Young Explorers

Little Voices. Big Discoveries.

A Flutter Web project for a Tamil-first collaborative discovery experience for
children aged 8–13. The current prototype includes the welcome experience and
local Create Room and Join Room flows.

Rooms use temporary nicknames and in-memory demo data. A room can be created
and joined within the same running app session, but it is not shared across
devices and disappears when the app process restarts. This is not live
multiplayer and does not include an AI Discovery Guide or discovery session.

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
- `lib/features/welcome/` — welcome screen and topic selection
- `lib/features/rooms/` — room models, local service and room screens
- `test/` — Flutter widget tests
- `web/` — Flutter Web entry point and metadata

The foundation uses Flutter SDK capabilities and the Material UI package. No
external service credentials are required.
