import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nammaworld_young_explorers/app/nammaworld_app.dart';

void main() {
  testWidgets('shows the NammaWorld welcome screen and topic previews', (
    tester,
  ) async {
    await tester.pumpWidget(const NammaWorldApp());

    expect(find.text('NammaWorld Young Explorers'), findsOneWidget);
    expect(find.text('Little Voices. Big Discoveries.'), findsOneWidget);
    expect(find.text('Create a room'), findsOneWidget);
    expect(find.text('Join a room'), findsOneWidget);
    expect(find.text('Space'), findsOneWidget);
    expect(find.text('Animals'), findsOneWidget);
    expect(find.text('Amazing Science'), findsOneWidget);
  });

  testWidgets('Create Room explains the placeholder and returns home', (
    tester,
  ) async {
    await tester.pumpWidget(const NammaWorldApp());
    await tester.tap(find.byKey(const ValueKey('create-room-button')));
    await tester.pumpAndSettle();

    expect(find.text('Create a room'), findsOneWidget);
    expect(
      find.textContaining('Room creation is coming in Phase 3.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('placeholder-back')));
    await tester.pumpAndSettle();

    expect(find.text('Little Voices. Big Discoveries.'), findsOneWidget);
  });

  testWidgets('Join Room explains the placeholder and returns home', (
    tester,
  ) async {
    await tester.pumpWidget(const NammaWorldApp());
    await tester.tap(find.byKey(const ValueKey('join-room-button')));
    await tester.pumpAndSettle();

    expect(find.text('Join a room'), findsOneWidget);
    expect(
      find.textContaining('Joining a room, including room-code checks'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('placeholder-back')));
    await tester.pumpAndSettle();

    expect(find.text('Little Voices. Big Discoveries.'), findsOneWidget);
  });

  testWidgets('selecting a topic gives visible feedback', (tester) async {
    await tester.pumpWidget(const NammaWorldApp());
    final spaceCard = find.byKey(const ValueKey('topic-space'));
    await tester.ensureVisible(spaceCard);
    await tester.pumpAndSettle();
    await tester.tap(spaceCard);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Space selected. Discovery sessions are coming in a later phase.',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('welcome layout fits desktop and narrow mobile widths', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(1280, 900), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const NammaWorldApp());
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'Welcome screen should not overflow at $size.',
      );
    }
  });
}
