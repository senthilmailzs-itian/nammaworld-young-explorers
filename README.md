# NammaWorld Young Explorers

Little Voices. Big Discoveries.

A Flutter Web project for a Tamil-first collaborative discovery experience for
children aged 8–13. The current prototype includes the welcome experience,
local Create Room and Join Room flows, and a prepared Space discovery journey
about Venus.

Space is the only available discovery topic. Animals and Amazing Science remain
visible as Coming soon and are blocked in both the welcome screen and local
room service. A discovery starts with two or three children in the room.

The Venus guide uses prepared responses, not live AI. Children enter text; the
prototype does not include microphone input or speech recognition. Venus
discovery content is available in prepared English, Tamil, and Tanglish. Most
interface controls remain in English.

Rooms use temporary nicknames and in-memory demo data. A room can be created
and joined within the same running app session, but it is not shared across
devices and disappears when the app process restarts. Typed session responses
are kept only in the current app session and are not sent to a server. This is
not live multiplayer or a live AI service.

## Run locally

Prerequisites: Flutter stable with web support and Google Chrome.

### Normal launch

On a machine without the build-directory access issue, run this from the
repository root:

```shell
flutter pub get
flutter run -d chrome
```

### Windows OneDrive launch workaround

On this Windows computer, the normal launch can fail when Flutter tries to
remove generated files under the repository's OneDrive `build` folder. From
the repository root, use a temporary build directory outside OneDrive:

```powershell
flutter config --build-dir=..\..\..\..\AppData\Local\Temp\nammaworld-flutter-build
flutter run -d chrome --web-port=8765
```

`flutter config --build-dir` changes Flutter's global setting on this computer,
not just this repository. The workaround moves generated build files; it does
not repair the underlying filesystem access issue. To restore this computer's
previous setting, run:

```powershell
flutter config --build-dir=build/phase2
```

To verify the project:

```shell
flutter analyze
flutter test
flutter build web
```

On this Windows computer, Flutter's global build directory is configured as
`build/phase2`. The standard `flutter build web` command was attempted for
Phase 4, but Flutter could not delete the existing `build/phase2/web/assets`
directory. Building to a separate ignored output folder succeeded:

```powershell
$output = Join-Path (Get-Location) 'build\phase4\web'
flutter build web --output="$output"
```

This is an output-path workaround; it does not repair the underlying file-access
issue or change Flutter's global configuration.

## Project structure

- `lib/app/` — application root and top-level configuration
- `lib/core/theme/` — shared application theme
- `lib/features/welcome/` — welcome screen and topic selection
- `lib/features/rooms/` — room models, local service and room screens
- `lib/features/discovery/` — prepared Venus content, session flow and summary
- `test/` — Flutter widget tests
- `web/` — Flutter Web entry point and metadata

The foundation uses Flutter SDK capabilities and the Material UI package. No
external service credentials are required.
