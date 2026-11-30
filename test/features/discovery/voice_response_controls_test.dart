import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nammaworld_young_explorers/features/discovery/models/discovery_content.dart';
import 'package:nammaworld_young_explorers/features/discovery/presentation/discovery_session_screen.dart';
import 'package:nammaworld_young_explorers/features/discovery/presentation/widgets/voice_response_controls.dart';
import 'package:nammaworld_young_explorers/features/discovery/services/discovery_session_service.dart';
import 'package:nammaworld_young_explorers/features/discovery/services/voice_recognition_service.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/child_participant.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/discovery_room.dart';

void main() {
  testWidgets('starts idle and requests recognition only after a tap', (
    tester,
  ) async {
    final controller = TextEditingController();
    final service = _FakeVoiceRecognitionService();
    await _pumpControls(tester, controller, service);

    expect(service.startedLocales, isEmpty);
    expect(find.text('Microphone is off.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('start-voice-input')));
    await tester.pump();

    expect(service.startedLocales, ['en-IN']);
    expect(service.state.status, VoiceRecognitionStatus.requestingPermission);
    expect(controller.text, isEmpty);
  });

  testWidgets('shows unsupported and denied states without blocking text', (
    tester,
  ) async {
    final controller = TextEditingController();
    final unsupported = _FakeVoiceRecognitionService(supported: false);
    await _pumpControls(tester, controller, unsupported);

    expect(find.byKey(const ValueKey('start-voice-input')), findsNothing);
    expect(find.textContaining('unavailable'), findsOneWidget);

    final denied = _FakeVoiceRecognitionService();
    await _pumpControls(tester, controller, denied);
    denied.denyPermission();
    await tester.pump();

    expect(find.textContaining('permission was denied'), findsOneWidget);
    expect(find.byKey(const ValueKey('retry-voice-input')), findsOneWidget);
    expect(find.byKey(const ValueKey('voice-test-transcript')), findsOneWidget);
  });

  testWidgets('recognition errors offer retry without discarding text', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Keep my idea');
    final service = _FakeVoiceRecognitionService();
    await _pumpControls(tester, controller, service);
    service.failRecognition();
    await tester.pump();

    expect(find.textContaining('Recognition failed'), findsOneWidget);
    expect(controller.text, 'Keep my idea');
    expect(find.byKey(const ValueKey('retry-voice-input')), findsOneWidget);
  });

  testWidgets('Tanglish voice is labelled experimental and stays text-only', (
    tester,
  ) async {
    final controller = TextEditingController();
    final service = _FakeVoiceRecognitionService();
    await _pumpControls(
      tester,
      controller,
      service,
      language: DiscoveryLanguage.tanglish,
    );

    expect(
      find.textContaining('Tanglish voice recognition is experimental'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('start-voice-input')), findsNothing);
    expect(find.byKey(const ValueKey('voice-test-transcript')), findsOneWidget);
    expect(service.startedLocales, isEmpty);
  });

  testWidgets('keeps recognized text editable and preserves it on retry', (
    tester,
  ) async {
    final controller = TextEditingController();
    final service = _FakeVoiceRecognitionService();
    await _pumpControls(tester, controller, service);

    await tester.tap(find.byKey(const ValueKey('start-voice-input')));
    service.publishRecognitionEvent('A real event supplied by the test double');
    await tester.pump();
    expect(controller.text, 'A real event supplied by the test double');

    await tester.enterText(
      find.byKey(const ValueKey('voice-test-transcript')),
      'My edited idea',
    );
    await tester.tap(find.byKey(const ValueKey('retry-voice-input')));
    await tester.pump();
    service.publishRecognitionEvent('one more phrase');
    await tester.pump();

    expect(controller.text, 'My edited idea one more phrase');
    expect(service.startedLocales, ['en-IN', 'en-IN']);
  });

  testWidgets('an edited voice transcript uses the normal session turn', (
    tester,
  ) async {
    const sessionService = DiscoverySessionService();
    final voiceService = _FakeVoiceRecognitionService();
    final session = sessionService.startSession(
      room: _readyRoom(),
      language: DiscoveryLanguage.english,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DiscoverySessionScreen(
          session: session,
          sessionService: sessionService,
          voiceRecognitionService: voiceService,
        ),
      ),
    );

    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));
    expect(find.text("It's Kavi's turn (1 of 2)."), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('start-voice-input')));
    voiceService.publishRecognitionEvent('Transcript from the test double');
    await tester.pump();
    expect(find.text("It's Kavi's turn (1 of 2)."), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('discovery-response-field')),
      'Child-edited idea',
    );
    await _tap(tester, find.byKey(const ValueKey('submit-discovery-response')));

    expect(find.text("It's Mina's turn (2 of 2)."), findsOneWidget);
    expect(voiceService.resetCount, 1);
  });

  testWidgets('empty text fallback does not advance the current turn', (
    tester,
  ) async {
    const sessionService = DiscoverySessionService();
    final voiceService = _FakeVoiceRecognitionService(supported: false);
    final session = sessionService.startSession(
      room: _readyRoom(),
      language: DiscoveryLanguage.english,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DiscoverySessionScreen(
          session: session,
          sessionService: sessionService,
          voiceRecognitionService: voiceService,
        ),
      ),
    );

    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));
    await _tap(tester, find.byKey(const ValueKey('submit-discovery-response')));

    expect(find.text("It's Kavi's turn (1 of 2)."), findsOneWidget);
    expect(find.textContaining('Not sure yet'), findsWidgets);
  });

  testWidgets('uses Tamil locale only when Tamil is selected', (tester) async {
    final controller = TextEditingController();
    final service = _FakeVoiceRecognitionService();
    await _pumpControls(
      tester,
      controller,
      service,
      language: DiscoveryLanguage.tamil,
    );

    await tester.tap(find.byKey(const ValueKey('start-voice-input')));
    await tester.pump();
    expect(service.startedLocales, ['ta-IN']);
  });
}

Future<void> _pumpControls(
  WidgetTester tester,
  TextEditingController controller,
  _FakeVoiceRecognitionService service, {
  DiscoveryLanguage language = DiscoveryLanguage.english,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            VoiceResponseControls(
              service: service,
              controller: controller,
              language: language,
            ),
            TextField(
              key: const ValueKey('voice-test-transcript'),
              controller: controller,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

DiscoveryRoom _readyRoom() {
  return DiscoveryRoom(
    code: 'ABC234',
    topic: 'Space',
    children: const [
      ChildParticipant(id: 'child-1', nickname: 'Kavi'),
      ChildParticipant(id: 'child-2', nickname: 'Mina'),
    ],
  );
}

class _FakeVoiceRecognitionService extends VoiceRecognitionService {
  _FakeVoiceRecognitionService({bool supported = true})
    : _supported = supported,
      super(
        initialState: VoiceRecognitionState(
          status: supported
              ? VoiceRecognitionStatus.idle
              : VoiceRecognitionStatus.unavailable,
          message: supported
              ? null
              : 'Voice recognition is unavailable in this browser.',
        ),
      );

  final bool _supported;
  final List<String> startedLocales = [];
  int resetCount = 0;

  @override
  bool get isSupported => _supported;

  @override
  Future<void> start({required String locale}) async {
    startedLocales.add(locale);
    updateState(
      const VoiceRecognitionState(
        status: VoiceRecognitionStatus.requestingPermission,
      ),
    );
  }

  void publishRecognitionEvent(String transcript) {
    updateState(
      VoiceRecognitionState(
        status: VoiceRecognitionStatus.transcriptReady,
        transcript: transcript,
        message: 'Transcript ready.',
      ),
    );
  }

  void denyPermission() {
    updateState(
      const VoiceRecognitionState(
        status: VoiceRecognitionStatus.permissionDenied,
        message: 'Microphone permission was denied. You can type instead.',
      ),
    );
  }

  void failRecognition() {
    updateState(
      const VoiceRecognitionState(
        status: VoiceRecognitionStatus.error,
        transcript: 'Keep my idea',
        message: 'Recognition failed. Try again or type your idea.',
      ),
    );
  }

  @override
  void stop() {}

  @override
  void cancel() {}

  @override
  void reset() {
    resetCount++;
    updateState(
      const VoiceRecognitionState(status: VoiceRecognitionStatus.idle),
    );
  }
}
