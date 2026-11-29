
# NammaWorld Young Explorers – Copilot Project Instructions

## 1. Project identity

Product: NammaWorld Young Explorers
Tagline: Little Voices. Big Discoveries.
Repository: senthilmailzs-itian/nammaworld-young-explorers
Category: Inclusive Education
Platform: Flutter, Dart and Flutter Web
Audience: Indian school-going children aged 8–13.

This is a solo-developer hackathon project. Prioritise a working, demonstrable prototype over production-scale complexity.

## 2. Original product idea

Build a Tamil-first, voice-powered collaborative discovery platform.

Children explore topics beyond their textbooks through conversations with friends and an AI Discovery Guide.

Every room must support:
- Minimum two children.
- Maximum three children.
- Exactly one AI Discovery Guide as facilitator.
- The AI Guide is not counted as a child participant.

Supported languages:
- Tamil.
- Tanglish (Tamil mixed with English).
- Simple English.

Discovery topics:
- Space.
- Animals.
- Amazing Science.

## 3. Required application features

1. Child-friendly welcome screen.
2. Create Room and Join Room.
3. Short room code and temporary nicknames.
4. Discovery room for two or three children.
5. AI Discovery Guide.
6. Topic selection.
7. Voice input where browser support allows.
8. Editable speech transcript.
9. Text input fallback.
10. Group discussion and speaking turns.
11. Gentle explanation of misconceptions.
12. Final discovery challenge.
13. Group learning summary.
14. Parent Corner.
15. Basic safety information.

## 4. Flagship demonstration

Implement a complete Space discovery session using Venus.

Verified educational fact:
A day on Venus, measured by its rotation relative to distant stars, is longer than its orbital year.

Opening question:
"Did you know a day on Venus is longer than a year on Venus? Why do you think that happens?"

Teach:
- Rotation means spinning on an axis.
- Revolution means travelling around the Sun.
- Venus rotates very slowly.

Finish with a short challenge question.

Keep explanations age-appropriate and factually grounded.

## 5. AI Discovery Guide behaviour

The AI Guide must:
- Introduce one interesting fact at a time.
- Ask one question at a time.
- Invite each child to participate.
- Encourage children to respond to one another.
- Ask useful follow-up questions.
- Gently clarify misconceptions.
- Avoid dominating the conversation.
- End with a discovery challenge and summary.

Never judge accent, grammar or speaking fluency.

## 6. Voice requirements

Implement browser microphone input when supported.

Show:
- Microphone permission state.
- Listening state.
- Processing state.
- Transcript.
- Transcript editing.
- Retry action.
- Recognition error.
- Text fallback.

Support prepared Tamil, Tanglish and English demo conversations.

Do not claim simulated responses are live AI.
Do not claim text input is real voice recognition.
If browser speech recognition is unsupported or permission is denied, explain the limitation and provide text input.

Do not require an API key to open or use the demo.

## 7. Child privacy and safety

- Use temporary nicknames.
- Do not request unnecessary personal information.
- Do not store raw voice recordings by default.
- Do not expose API keys in client code.
- Never claim moderation guarantees complete safety.
- Provide pause and end-session controls.
- Keep discussion age-appropriate.
- Clearly label demo-only safety and parent features.
- Never expose one room's data to another room.

## 8. Technical architecture

Use Flutter and Dart.
Target Flutter Web first for the hackathon evaluator.
Use responsive layouts for desktop and mobile browsers.

Organise code into:
- core
- models
- data
- services
- features
- shared widgets

Keep UI separate from business logic.
Use reusable widgets and clear model classes.
Keep dependencies minimal.

Start with local demo data and mock services.
Keep optional backend and AI integrations behind service interfaces.

## 9. Docker and evaluation

Provide:
- Dockerfile.
- docker-compose.yml.
- .dockerignore.
- .env.example.
- README.md.

The application must:
- Build for Flutter Web.
- Start through Docker Compose.
- Serve the actual application on the configured port.
- Display its main screen without a .env file.
- Work without external API keys.
- Display useful key-not-configured messages if optional integrations are added.

Never commit real secrets.

## 10. Code quality

Write meaningful original implementation code.
Avoid generating a single monolithic Dart file.
Use null safety.
Handle loading, empty and error states.
Add tests for important user flows.

Before claiming completion, run:
- flutter pub get
- flutter analyze
- flutter test
- flutter build web
- docker compose build
- docker compose up

Report commands that could not be executed honestly.

Target at least 300 lines of meaningful original code, not generated filler.

## 11. Development discipline

Implement incrementally:
1. Project foundation.
2. Theme and welcome screen.
3. Room creation and joining.
4. Discovery experience.
5. Voice demo.
6. Challenge and summary.
7. Parent Corner.
8. Docker.
9. Documentation and tests.

Before editing, inspect existing files.
Do not overwrite working implementation unnecessarily.
After each milestone, explain changed files and verification results.
Do not publish, delete or overwrite GitHub content without explicit user approval.