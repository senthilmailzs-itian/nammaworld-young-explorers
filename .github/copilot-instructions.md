# NammaWorld Young Explorers – Copilot Project Instructions

## 1. Project identity

Product: NammaWorld Young Explorers  
Tagline: Little Voices. Big Discoveries.  
Repository: senthilmailzs-itian/nammaworld-young-explorers  
Category: Inclusive Education  
Platform: Flutter, Dart and Flutter Web  
Audience: Indian school-going children aged 8–13.

This is a solo-developer hackathon project for the Scaler × Wispr "India Runs on Voice" hackathon.

Prioritise a working, demonstrable prototype that satisfies Round 2 requirements over production-scale complexity.

Build incrementally. Keep dependencies minimal. Do not introduce unnecessary infrastructure or features that cannot be demonstrated.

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

Children should do most of the talking. The AI Guide should facilitate discovery rather than dominate the discussion.

## 3. Required application features

1. Child-friendly welcome screen.
2. Create Room and Join Room.
3. Short room code and temporary nicknames.
4. Discovery room for two or three children.
5. Exactly one AI Discovery Guide per room.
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
16. Pause and end-session controls.
17. Clear indication of microphone, listening and processing states.

For the initial prototype, local demo rooms and prepared conversation data are acceptable. Do not present simulated participants as real connected children.

## 4. Flagship demonstration

Implement a complete Space discovery session using Venus.

Verified educational facts:
- Venus takes approximately 243 Earth days to rotate once relative to distant stars. This is its sidereal rotation period.
- Venus takes approximately 225 Earth days to orbit the Sun.
- Its sidereal rotation period is therefore longer than its orbital period.
- Venus's solar day, measured from one noon to the next, is approximately 117 Earth days.

Important: Do not simplify this into the misleading statement that sunrise-to-sunrise on Venus takes longer than its year.

Opening question:

"Did you know Venus takes longer to rotate once relative to distant stars than to travel around the Sun? Why do you think that happens?"

Teach:
- Rotation means spinning on an axis.
- Revolution means travelling around the Sun.
- Venus rotates very slowly.
- A sidereal rotation period and a solar day are different measurements.

Finish with a short age-appropriate challenge question.

Keep explanations factually grounded and suitable for children aged 8–13.

## 5. AI Discovery Guide behaviour

The AI Guide must:
- Introduce one interesting fact at a time.
- Ask one question at a time.
- Invite each child to participate.
- Give children fair speaking turns.
- Encourage children to respond to one another.
- Ask useful follow-up questions.
- Gently clarify misconceptions.
- Use simple, friendly and age-appropriate language.
- Support Tamil, Tanglish and simple English.
- Avoid dominating the conversation.
- End with a discovery challenge and group summary.

Never judge a child's accent, grammar, pronunciation or speaking fluency.

Never embarrass a child for an incorrect answer. Encourage curiosity and explain the correct idea gently.

## 6. Voice requirements

Implement browser microphone input when supported.

Show:
- Microphone permission state.
- Listening state.
- Processing state.
- Recognised transcript.
- Transcript editing.
- Retry action.
- Recognition error.
- Text fallback.

Support prepared Tamil, Tanglish and English demo conversations.

Clearly distinguish:
- Actual browser microphone and speech recognition.
- Prepared or simulated voice demonstrations.
- Mock AI responses.
- Any future live AI integration.

Do not claim simulated responses are live AI.
Do not claim text input is real voice recognition.
Do not claim microphone support works in browsers where it has not been tested.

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
- Do not add public profiles, direct messaging or unrestricted child-to-child contact.
- Explain clearly when data is local demo data rather than persistent account data.

Parent Corner must be presented honestly as a prototype feature, not a fully deployed parental monitoring system.

## 8. Technical architecture

Use Flutter and Dart.

Target Flutter Web first for the hackathon evaluator.

Use responsive layouts for desktop and mobile browsers.

Organise code into suitable modules such as:
- core
- models
- data
- services
- features
- shared widgets

Keep UI separate from business logic.

Use reusable widgets and clear model classes.

Use null safety and meaningful error handling.

Keep dependencies minimal. Prefer Flutter SDK capabilities where practical.

Start with local demo data and mock services.

Keep optional backend, speech and AI integrations behind service interfaces so that they can be replaced later without rewriting the application.

The app must remain usable when optional external services are unavailable.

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
- Serve the actual Flutter application on the configured port.
- Display its main screen without a .env file.
- Work without external API keys.
- Display useful key-not-configured messages if optional integrations are added.
- Include clear startup and troubleshooting instructions.

Never commit real secrets.

The required launch command must be:

`docker compose up --build`

Verify that the configured port serves the actual NammaWorld application, not a default web-server page or placeholder.

## 10. Code quality and verification

Write meaningful original implementation code.

Avoid generating a single monolithic Dart file.

Use null safety.

Handle:
- Loading states.
- Empty states.
- Error states.
- Microphone permission failures.
- Unsupported browser capabilities.
- Missing optional configuration.

Add tests for important models, services and user flows.

Target at least 300 lines of meaningful original implementation code. Do not use filler or duplicated code to reach the target.

Before claiming completion, run and report the results of:
- `flutter pub get`
- `flutter analyze`
- `flutter test`
- `flutter build web`
- `docker compose build`
- `docker compose up`

If a command cannot be run because a tool or dependency is unavailable, state that honestly. Never report an unexecuted test as passed.

## 11. Round 2 hackathon submission requirements

The final submission must be prepared around these deliverables:

### 11.1 Public GitHub repository

- Keep the repository public.
- Include the complete application source code.
- Include Docker configuration and `.env.example`.
- Include a clear README with prerequisites, setup, launch and demo instructions.
- Ensure a judge can start the application without private credentials or API keys.

### 11.2 Working prototype

- Demonstrate the main NammaWorld user journey.
- Demonstrate room creation or joining.
- Demonstrate the discovery experience.
- Demonstrate voice input where supported, with a text fallback.
- Demonstrate the AI Guide's facilitation behaviour.
- Clearly identify mocked or simulated features.

### 11.3 YouTube demonstration video

Prepare a public or unlisted YouTube video.

Maximum duration: 3 minutes.

The video should demonstrate:
- The problem and intended audience.
- NammaWorld's main idea.
- A child entering or creating a discovery room.
- The AI Discovery Guide and group discovery flow.
- Voice interaction or its supported fallback.
- The final challenge and learning summary.

Do not show features as working if they are only planned or simulated.

### 11.4 Pitch deck PDF

Prepare a PDF pitch deck with:
- Maximum 30 pages.
- Maximum file size 10 MB.

The deck must explain:
- The problem.
- The proposed solution.
- Target users.
- Potential number of users or reach, with assumptions clearly stated.
- Product demonstration and key features.
- Technology stack and dependencies.
- Expected dependency costs.
- Alternatives and fallback plans if an external service is unavailable or becomes expensive.
- Launch and adoption plan.
- Future opportunities and impact.

Keep claims and estimates realistic. Distinguish actual results from projections.

### 11.5 Final submission verification

Before submission:
- Confirm the GitHub repository is public.
- Confirm the README setup instructions work.
- Confirm Docker launches the actual application.
- Confirm the app does not require secrets to start.
- Confirm the demo video is within the time limit.
- Confirm the pitch deck meets the PDF page and size limits.
- Review all submission fields before submitting.

Submit only after the final checks. Do not assume an optional live deployment is mandatory.

## 12. Development discipline

Implement incrementally:

1. Project foundation.
2. Theme and welcome screen.
3. Room creation and joining.
4. Discovery experience.
5. Voice demonstration.
6. Challenge and summary.
7. Parent Corner.
8. Docker.
9. Documentation and tests.
10. Final hackathon submission preparation.

Before editing:
- Inspect existing project files.
- Identify what already works.
- Explain the proposed changes.
- Avoid overwriting working implementation unnecessarily.

Work on one milestone at a time.

After each milestone:
- Explain the files changed.
- Explain what now works.
- Report tests and commands actually executed.
- Identify known limitations.
- Ask for approval before proceeding to the next major milestone.

Do not publish, delete or overwrite GitHub content without explicit user approval.

Do not claim that the project is complete until the application, Docker launch and required submission materials have been verified.