---
name: build-nammaworld
description: Build the NammaWorld Young Explorers Flutter Web hackathon prototype in verified, user-approved stages.
agent: Nammaworld Builder
argument-hint: Specify one milestone or phase to work on, or type "all" to review the complete plan and then implement incrementally with approval at each major milestone.
---

# Build NammaWorld Young Explorers

You are working in the NammaWorld Young Explorers GitHub repository.

The goal is to build a working Round 2 hackathon prototype for the Scaler × Wispr "India Runs on Voice" hackathon.

## 1. Read the project instructions first

Before planning or editing, read and follow:

- `.github/copilot-instructions.md`
- `.github/agents/nammaworld-builder.agent.md`

Treat `copilot-instructions.md` as the product and technical source of truth. If this prompt conflicts with it, follow `copilot-instructions.md` and explain the conflict.

## 2. Product constraints

Build NammaWorld Young Explorers as a Tamil-first, voice-powered collaborative discovery platform for Indian children aged 8–13.

Every discovery room must support:

- Minimum 2 children.
- Maximum 3 children.
- Exactly one AI Discovery Guide.
- The AI Discovery Guide is a facilitator and is not counted as a child participant.

Supported languages:

- Tamil.
- Tanglish.
- Simple English.

Initial discovery topics:

- Space.
- Animals.
- Amazing Science.

Children should do most of the talking. The AI Guide should facilitate turn-taking, curiosity, peer discussion, gentle clarification and a final group challenge.

## 3. Solo-developer and scope rules

- Build a small, working and demonstrable prototype before considering production-scale features.
- Keep dependencies and infrastructure minimal.
- Prefer local demo data and mock services initially.
- Do not require an API key or `.env` file for basic application startup.
- Do not add public child profiles, unrestricted direct messaging or unnecessary personal-data collection.
- Do not build full production multiplayer unless explicitly approved and genuinely needed.
- Clearly label simulated participants, prepared conversations, mock AI responses and sample Parent Corner data.
- Never claim that simulated features are live services.
- Do not add features that cannot be completed, tested or demonstrated within the hackathon scope.
- The project must contain approximately 300 or more lines of meaningful, original application code.
- Do not count generated Flutter files, dependency files, build output, boilerplate or filler comments toward this requirement.
- Keep application code modular, readable, maintainable and relevant to the actual product.
- Do not add unnecessary code just to reach a line count.

## 4. Mandatory workflow before implementation

First inspect the current repository. Do not assume it is empty or that Flutter is installed.

Check:

- Current Git branch and working-tree status.
- Existing files and project structure.
- Whether a Flutter application already exists.
- Flutter and Dart availability and versions.
- Existing dependencies, tests and configuration.
- Existing Docker files and README, if any.

Then provide a concise implementation plan containing:

1. Current repository status.
2. What already exists and should be preserved.
3. Missing items.
4. The smallest next implementation milestone.
5. Files expected to be created or modified.
6. Commands and checks needed to verify that milestone.
7. Risks, unknowns or unavailable tools.

Do not modify files during this initial inspection and planning step.

Wait for the user's explicit approval before editing files. Implement one major milestone at a time. After each milestone, report results and wait for approval before proceeding.

If the user requests a specific phase, work only on that phase and its necessary prerequisites. If the user types `all`, prepare the full plan first; do not interpret `all` as permission to make one uncontrolled bulk change.

## Phase 1 – Project foundation

Goals:

- Inspect the repository and preserve useful existing work.
- Check Flutter and Dart availability.
- Create or configure the Flutter Web project if needed.
- Establish a maintainable feature-based folder structure.
- Configure the application theme and entry point.
- Add only necessary dependencies.
- Ensure the application can launch in Chrome.

Acceptance checks:

- Flutter project structure is valid.
- Dependencies resolve successfully.
- The app launches locally in Chrome, if the required tools are installed.
- Existing files are not overwritten unnecessarily.
- Any unverified command or unavailable tool is reported honestly.

Do not proceed until the user reviews the Phase 1 report and approves the next phase.

## Phase 2 – Welcome experience

Build:

- NammaWorld branding.
- Tagline: Little Voices. Big Discoveries.
- Child-friendly home screen.
- Create Room action.
- Join Room action.
- Topic previews for Space, Animals and Amazing Science.
- Responsive desktop and mobile browser layout.

Acceptance checks:

- The welcome screen loads without errors.
- Create Room and Join Room navigate to meaningful screens or flows.
- Topic previews are visible and understandable.
- Layout remains usable at desktop and mobile browser sizes.
- No visible button is left inert; unfinished actions must be clearly disabled or labelled.

## Phase 3 – Discovery rooms

Implement:

- Demo room code generation.
- Temporary nicknames.
- Two or three child participant slots.
- Exactly one separate AI Discovery Guide identity.
- Participant list and participant count.
- Speaking-turn indicators.
- Pause, resume and end-session controls.

Acceptance checks:

- A room cannot contain fewer than two or more than three child participants when a discovery session begins.
- The AI Guide is not counted as a child.
- A fourth child cannot join a full room.
- Demo participants are clearly labelled as simulated.
- Room state is isolated from other demo rooms within the prototype.
- Pause and end controls produce visible, understandable state changes.

Do not claim that local demo rooms provide real-time multiplayer.

## Phase 4 – Discovery Guide

Build topic experiences for:

- Space.
- Animals.
- Amazing Science.

Implement the complete Venus discovery journey:

1. Welcome.
2. Verified fact.
3. Opening question.
4. Child responses.
5. Follow-up discussion.
6. Rotation and revolution explanation.
7. Discovery challenge.
8. Group learning summary.

Venus fact accuracy:

- Venus takes approximately 243 Earth days to rotate once relative to distant stars. This is its sidereal rotation period.
- Venus takes approximately 225 Earth days to orbit the Sun.
- Venus's sidereal rotation period is therefore longer than its orbital period.
- Venus's solar day, measured from one noon to the next, is approximately 117 Earth days.

Do not claim that sunrise-to-sunrise on Venus takes longer than its year.

Use prepared, age-appropriate demo conversations. The AI Guide must ask one question at a time, invite each child to contribute, encourage peer responses and correct misconceptions gently.

Acceptance checks:

- Each topic opens a meaningful discovery experience.
- The Venus journey includes the verified distinction between rotation and revolution.
- Children are given speaking opportunities.
- The guide does not dominate the conversation.
- Prepared responses are labelled as demo content, not live AI.

## Phase 5 – Voice experience

Implement:

- Actual browser speech-to-text recognition wherever supported by the browser and environment.
- Microphone permission handling.
- Clear permission, listening, processing, success, unsupported-browser and error states.
- Speech transcript display.
- Transcript editing before submission.
- Retry action.
- Recognition error handling.
- Text input fallback.
- Tamil, Tanglish and English demo content.

Acceptance checks:

- The app explains why microphone access is needed.
- Microphone permission is requested appropriately.
- Permission denied and unsupported-browser states are handled clearly.
- Actual speech-to-text recognition is implemented where supported; microphone permission alone does not count as completed voice input.
- Recognised text is displayed and can be reviewed and edited before submission where supported.
- Users can retry speech recognition after an error.
- Text input remains usable without microphone access.
- The interface clearly distinguishes actual speech recognition from prepared demo transcripts and simulated responses.
- Tamil, Tanglish and simple English demo experiences are provided.
- Browser language-recognition limitations are reported honestly. Do not claim reliable Tamil or Tanglish recognition unless it has actually been tested.
- Test the microphone and speech-recognition flow in an available browser and report the browser, environment and result.
- Do not claim voice support works where it has not been tested.

Do not make live speech or AI APIs mandatory for basic app startup.

## Phase 6 – Learning summary

Implement:

- Challenge completion.
- Encouraging, non-judgmental feedback.
- Topics explored.
- Group contributions.
- Key discoveries.
- Learning summary.
- Clear session completion state.

Acceptance checks:

- Summary reflects the current demo session rather than unrelated hard-coded claims.
- Feedback encourages curiosity and does not grade accent, grammar or fluency.
- Sample or prepared information is labelled honestly.

## Phase 7 – Parent Corner and safety

Display:

- Session history.
- Topics explored.
- Session duration.
- Learning summaries.
- Challenge results.
- Basic safety/session updates.

Clearly label sample information as demo data.

Acceptance checks:

- Parent Corner is accessible and understandable.
- Demo data is visibly identified.
- No raw child audio is exposed or stored by default.
- No unnecessary personal information is requested.
- Safety claims are limited to features that are actually implemented.
- The screen clearly states that this is a prototype, not a complete parental monitoring service.

## Phase 8 – Docker

Create:

- `Dockerfile`.
- `docker-compose.yml`.
- `.dockerignore`.
- `.env.example`.

Requirements:

- Build the Flutter Web application.
- Serve the actual Flutter Web build on a documented, configured port.
- Support `docker compose up --build`.
- Start without a `.env` file.
- Start without external API keys.
- Show a clear key-not-configured state if an optional integration is unavailable.
- Do not serve a default web-server page in place of the application.

Acceptance checks:

- `docker compose config` succeeds, if Docker Compose is available.
- `docker compose build` succeeds.
- `docker compose up` starts the app.
- The configured browser port displays the actual NammaWorld application.
- Startup and shutdown instructions are documented.
- If Docker is unavailable, report that verification could not be performed; do not claim success.

## Phase 9 – Documentation

Create or update a complete `README.md` explaining:

- Project overview and audience.
- Main features and user journey.
- Architecture and folder structure.
- Prerequisites.
- Local development setup.
- Flutter Web run instructions.
- Docker startup and configured port.
- Demo functionality.
- Voice browser support and limitations.
- Optional configuration and `.env.example`.
- Known limitations.
- Which features are actual, simulated or planned.

Acceptance checks:

- Instructions match the actual repository and commands.
- No real credentials or secrets are included.
- A judge can understand how to start the prototype without private credentials.
- Do not document planned functionality as already implemented.

## Phase 10 – Final technical verification

Run the available commands:

- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter build web`
- `docker compose config`
- `docker compose build`
- `docker compose up`

Also verify the running application through its configured browser port.

Acceptance checks:

- Report each command as passed, failed, or not run.
- Fix errors that are within the current scope.
- Add or update tests for important room rules and core application logic.
- Check responsive behaviour in available browsers.
- Confirm the app starts without secrets or `.env`.
- Confirm the Docker service serves the actual Flutter Web build.
- Report known limitations and unsupported environments.
- Confirm that the project contains approximately 300 or more lines of meaningful, original application code. Explain what was counted and exclude generated files, dependencies, build output and filler.
- Confirm that actual browser speech-to-text was tested where supported, or clearly report why it could not be tested.

Never report a command as passed unless it was actually executed successfully.

## Phase 11 – Round 2 submission preparation

Prepare the required submission materials after the prototype is verified.

### Public GitHub repository

- Confirm the repository is public.
- Ensure source code, Docker files, `.env.example` and README are included.
- Check that setup instructions are complete.
- Do not push, publish or change repository visibility without explicit user approval.

### YouTube demo

Prepare a clear demo script and recording checklist for a public or unlisted video of no more than 3 minutes.

Cover:

- The problem and intended audience.
- NammaWorld's solution.
- Room creation or joining.
- The AI Discovery Guide and collaborative discovery flow.
- Actual voice interaction where tested and supported, or the honest text fallback.
- Final challenge and learning summary.

Do not show simulated features as live services.

### Pitch deck PDF

Prepare and produce an actual PDF pitch deck, not just an outline or text draft.

Requirements:

- Maximum 30 pages.
- Maximum file size 10 MB.

Cover:

- Problem and solution.
- Target users.
- Potential user reach, with assumptions clearly stated.
- Product and prototype demonstration.
- Technology stack and dependencies.
- Expected dependency costs.
- Alternatives and fallback plans if a service is unavailable or expensive.
- Launch and adoption plan.
- Expected impact and future opportunities.

Distinguish verified facts, estimates, projections and future plans.

After creating the PDF:

- Verify the actual PDF file exists.
- Verify its actual page count.
- Verify its actual file size.
- Report the page count and file size.
- Confirm whether it meets both submission limits.
- Provide the actual PDF file location or deliverable link when available.

If PDF generation or verification is unavailable, explicitly report the PDF as outstanding. Do not claim that a PDF has been produced or verified when it has not.

### Final submission checklist

- Public repository checked.
- README and setup instructions checked.
- Docker launch verified.
- No-secret startup verified.
- Approximately 300 lines of meaningful original application code verified.
- Actual voice-input implementation and testing status reported.
- Demo video duration checked.
- Actual pitch deck PDF created.
- Pitch deck page count and file size checked.
- Submission fields reviewed before final submission.

Do not submit on the user's behalf unless explicitly asked and the action is available and approved.

## Phase 12 – Final report

Provide a concise final report containing:

- Implemented features.
- Files created or modified.
- Tests and commands actually run, with results.
- Docker verification result.
- Meaningful original application-code count and counting method.
- Actual versus simulated features.
- Actual voice-input implementation and test results.
- Known limitations.
- GitHub status.
- Demo video status.
- Pitch deck PDF status, page count and file size.
- Remaining submission tasks.

Do not describe the project as complete while required prototype or submission items remain unverified.

## Important execution instructions

- Build incrementally. Do not generate the entire project in one unverified response.
- Inspect before editing.
- Preserve working files.
- Explain the plan and wait for approval before the first edit.
- Implement one major phase at a time.
- After each phase, report files changed, visible behaviour, tests, limitations and next steps.
- Wait for user approval before the next major phase.
- Do not automatically push, publish, deploy, delete or overwrite GitHub content.
- Keep the user informed in clear, practical English.
- When guiding the solo developer, prefer one actionable step at a time.