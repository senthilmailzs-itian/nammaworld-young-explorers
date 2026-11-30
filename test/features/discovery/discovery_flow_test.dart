import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nammaworld_young_explorers/features/discovery/models/discovery_content.dart';
import 'package:nammaworld_young_explorers/features/discovery/presentation/discovery_session_screen.dart';
import 'package:nammaworld_young_explorers/features/discovery/services/discovery_session_service.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/child_participant.dart';
import 'package:nammaworld_young_explorers/features/rooms/models/discovery_room.dart';

void main() {
  testWidgets('Venus journey rotates turns and summarizes real responses', (
    tester,
  ) async {
    final service = const DiscoverySessionService();
    var session = service.startSession(
      room: _readyRoom(),
      language: DiscoveryLanguage.english,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DiscoverySessionScreen(session: session, sessionService: service),
      ),
    );

    expect(find.text('Meet your Discovery Guide'), findsOneWidget);
    expect(find.textContaining('not live AI'), findsWidgets);
    expect(
      find.textContaining('No microphone or speech recognition'),
      findsOneWidget,
    );
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));

    expect(find.textContaining('243 Earth days'), findsOneWidget);
    expect(find.textContaining('225 Earth days'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));

    expect(
      find.text(
        'Did you know Venus takes longer to rotate once relative to distant '
        'stars than to travel around the Sun? Why do you think that happens?',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('Voice input is unavailable in this app environment'),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('discovery-response-field')),
      findsOneWidget,
    );
    expect(find.text("It's Kavi's turn (1 of 2)."), findsOneWidget);
    await _answer(tester, 'Maybe Venus spins very slowly.');
    expect(find.text("It's Mina's turn (2 of 2)."), findsOneWidget);
    await _answer(tester, 'Perhaps the orbit takes less time.');

    expect(find.text('Listen and respond to a friend'), findsOneWidget);
    expect(find.textContaining("Mina's idea"), findsOneWidget);
    await _answer(tester, 'I agree with Mina.');
    expect(find.textContaining("Kavi's idea"), findsOneWidget);
    await _answer(tester, 'Kavi made me think of spinning.');

    expect(find.textContaining('Two kinds of motion'), findsOneWidget);
    expect(find.textContaining('117 Earth days'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));

    expect(find.text('Which one describes rotation?'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('concept-choice-orbit')));
    expect(find.textContaining('easy to mix up'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));
    expect(find.text("It's Mina's turn (2 of 2)."), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('concept-choice-spin')));
    expect(find.textContaining('Rotation is a spin'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));

    expect(find.textContaining('which takes longer on Venus'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('challenge-choice-rotation')));
    expect(find.textContaining('About 243 days is longer'), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));

    expect(find.text('Our Venus discoveries'), findsOneWidget);
    expect(find.text('Ideas shared (4)'), findsOneWidget);
    expect(
      find.textContaining('Maybe Venus spins very slowly.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Kavi made me think of spinning.'),
      findsOneWidget,
    );
    expect(find.textContaining('Group choice:'), findsOneWidget);
    expect(find.textContaining('about 243 days'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('language can be selected before the prepared script begins', (
    tester,
  ) async {
    final service = const DiscoverySessionService();
    final session = service.startSession(
      room: _readyRoom(),
      language: DiscoveryLanguage.english,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DiscoverySessionScreen(session: session, sessionService: service),
      ),
    );

    await tester.tap(find.byKey(const ValueKey('discovery-language')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('தமிழ்').last);
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const ValueKey('continue-discovery-button')));

    expect(find.textContaining('தொலைவில் உள்ள நட்சத்திரங்களை'), findsOneWidget);
  });

  testWidgets('session can pause, resume, and end with a partial summary', (
    tester,
  ) async {
    final service = const DiscoverySessionService();
    final session = service.startSession(
      room: _readyRoom(),
      language: DiscoveryLanguage.english,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DiscoverySessionScreen(session: session, sessionService: service),
      ),
    );

    await tester.tap(find.byTooltip('Session controls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pause discovery'));
    await tester.pumpAndSettle();
    expect(
      find.text('Take your time. The discovery is paused.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('resume-discovery-button')));
    await tester.pumpAndSettle();
    expect(find.text('Meet your Discovery Guide'), findsOneWidget);

    await tester.tap(find.byTooltip('Session controls'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End discovery').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('End and see summary'));
    await tester.pumpAndSettle();

    expect(find.textContaining('This is a partial summary'), findsOneWidget);
    expect(find.text('The group challenge was not answered.'), findsOneWidget);
  });

  testWidgets('session layout fits phone and desktop widths', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    final service = const DiscoverySessionService();

    for (final size in [const Size(1280, 900), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      final session = service.startSession(
        room: _readyRoom(),
        language: DiscoveryLanguage.english,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: DiscoverySessionScreen(
            key: ValueKey(size),
            session: session,
            sessionService: service,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}

Future<void> _answer(WidgetTester tester, String text) async {
  await tester.enterText(
    find.byKey(const ValueKey('discovery-response-field')),
    text,
  );
  await _tap(tester, find.byKey(const ValueKey('submit-discovery-response')));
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
