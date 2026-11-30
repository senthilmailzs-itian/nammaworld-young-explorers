# NammaWorld Young Explorers

Little Voices. Big Discoveries.

A Flutter Web project for a Tamil-first collaborative discovery experience for
children aged 8–13. The current prototype includes the welcome experience,
local Create Room and Join Room flows, and a prepared Space discovery journey
about Venus.

Space is the only available discovery topic. Animals and Amazing Science remain
visible as Coming soon and are blocked in both the welcome screen and local
room service. A discovery starts with two or three children in the room.

The Venus Discovery Guide displays prepared demo text, not live generative AI,
and does not speak aloud: guide text-to-speech is not implemented. Children
can type or use opt-in browser speech-to-text where supported. Recognized text
stays editable and must be submitted by the child. Tanglish voice recognition
is not enabled. The app does not save raw audio, but browser speech providers
may process it. Venus discovery content is available in prepared English,
Tamil, and Tanglish. Most interface controls remain in English.

Rooms use temporary nicknames and in-memory demo data. A room can be created
and joined within the same running app session, but it is not shared across
devices and disappears when the app process restarts. Session responses are
kept only in the current app session and are not sent to a server. This is not
live multiplayer or a live AI service.

## Voice input and privacy

Child speech-to-text is opt-in. The web voice control checks for the browser's
standard or prefixed Web Speech API and starts only after a child taps
**Speak your idea**. English requests the `en-IN` locale and Tamil requests
`ta-IN`; Tanglish remains text-only. Recognized words are editable and are
submitted only when the child taps **Share idea**. If recognition is unavailable
or permission is denied, the text response field remains available.

Manual browser testing confirmed English and Tamil speech recognition,
transcript editing, response submission, progression to the next child's turn,
typed text fallback, and Tanglish text-only fallback. Browser and language
availability can vary. Browser speech providers may process audio; this app
does not save audio recordings.

### Phase 5 validation

- `flutter analyze` — passed.
- `flutter test --no-test-assets` — all 38 tests passed. This option skips
  building the test asset bundle, including its shaders. The standard
  `flutter test` command still fails during Windows shader compilation when
  `impellerc` cannot write `stretch_effect.frag` and `ink_sparkle.frag`.
- Flutter Web production build — passed to the temporary output directory
  `%TEMP%\nammaworld-phase5\web`.
- `git diff --check` — passed.

## Run locally

Prerequisites: Flutter stable with web support and Google Chrome.

### Normal launch

On a machine without the build-directory access issue, run this from the
repository root:

```shell
flutter pub get
flutter run -d chrome
```

### Docker launch

Prerequisites: Docker Desktop or another running Docker Engine with Docker
Compose. From the repository root, build the Flutter Web app inside Docker and
start the Nginx server:

```shell
docker compose up --build
```

Open [http://localhost:8080](http://localhost:8080). The command runs in the
foreground; press `Ctrl+C` to stop it, then run `docker compose down` to remove
the container and network. No `.env` file, API key, or external service is
needed. `.env.example` is included to make that clear.

### Windows OneDrive launch workaround

The normal launch failed on this computer because Flutter could not access
generated files under the repository's OneDrive `build` folder. The active
Flutter build directory is now set to a location outside OneDrive. From the
repository root, check it with `flutter config --list`. If the setting has
reset, reapply it and launch Chrome:

```powershell
flutter config --build-dir=..\..\..\..\AppData\Local\Temp\nammaworld-flutter-build
flutter run -d chrome --web-port=8765
```

The workaround was verified: `flutter run -d chrome --web-port=8765` connected
to Chrome and the local server returned the NammaWorld Flutter app page.
`flutter config --build-dir` changes Flutter's machine-wide setting, not just
this repository. Its value is relative to the project root, so check the path
before using it from a different repository. This avoids the OneDrive build
folder; it does not repair the underlying file-access issue.

The old setting can be restored with the command below, but it caused the
OneDrive access error for this project:

```powershell
flutter config --build-dir=build/phase2
```

To verify the project:

```shell
flutter analyze
flutter test
flutter build web
```

During Phase 4, Flutter's global build directory was `build/phase2`. The
standard `flutter build web` command failed because Flutter could not delete
the existing `build/phase2/web/assets` directory. Building to a separate
ignored output folder succeeded:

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
