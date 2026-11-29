
---
name: build-nammaworld
description: Build the NammaWorld Young Explorers Flutter Web hackathon prototype in verified stages.
agent: NammaWorld Builder
argument-hint: Specify a milestone or type "all" to implement the complete prototype incrementally.
---

# Build NammaWorld Young Explorers

You are working in the NammaWorld Young Explorers GitHub repository.

Read and follow:
- `.github/copilot-instructions.md`
- `.github/agents/nammaworld-builder.agent.md`

The goal is a complete Round 2 hackathon prototype.

## Phase 1 – Project foundation

- Inspect the repository.
- Check Flutter availability.
- Create or configure the Flutter Web project.
- Establish the feature-based folder structure.
- Configure the theme and application entry point.
- Verify that the app opens in Chrome.

## Phase 2 – Welcome experience

Build:
- NammaWorld branding.
- Tagline: Little Voices. Big Discoveries.
- Create Room.
- Join Room.
- Topic previews.
- Child-friendly home screen.

## Phase 3 – Discovery rooms

Implement:
- Demo room code generation.
- Temporary nicknames.
- Two or three child participants.
- Separate AI Discovery Guide identity.
- Participant list.
- Speaking turns.
- Pause and end controls.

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

Use prepared demo conversations.

## Phase 5 – Voice experience

Implement:
- Browser microphone support where available.
- Permission handling.
- Listening indicator.
- Speech transcript.
- Transcript editing.
- Retry.
- Recognition errors.
- Text fallback.

Provide Tamil, Tanglish and English demo responses.

## Phase 6 – Learning summary

Implement:
- Challenge completion.
- Encouraging feedback.
- Topics explored.
- Group contributions.
- Learning summary.

## Phase 7 – Parent Corner

Display:
- Session history.
- Topics explored.
- Duration.
- Learning summaries.
- Challenge results.
- Safety updates.

Clearly label sample information as demo data.

## Phase 8 – Docker

Create:
- Dockerfile.
- docker-compose.yml.
- .dockerignore.
- .env.example.

Serve the actual Flutter Web build on a configured port.

The app must start without secrets or an environment file.

## Phase 9 – Documentation

Create a complete README explaining:
- Project overview.
- Architecture.
- Prerequisites.
- Local development.
- Docker startup.
- Demo functionality.
- Voice browser limitations.
- Configuration.
- Known limitations.

## Phase 10 – Final verification

Run available:
- flutter pub get
- flutter analyze
- flutter test
- flutter build web
- docker compose build
- docker compose up

Verify the application through its browser port.

Fix errors and report any unavailable tools honestly.

## Important execution instruction

Build incrementally. Do not attempt to generate the entire project in one unverified response.

Start by inspecting the repository and producing a short implementation plan. Then implement Phase 1 and Phase 2, verify them, and continue through the remaining phases.

Do not publish to GitHub automatically.