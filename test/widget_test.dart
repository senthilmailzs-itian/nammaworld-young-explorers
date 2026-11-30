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
    expect(find.text('Coming soon'), findsNWidgets(2));
  });

  testWidgets('Space is selectable and planned topics are unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(const NammaWorldApp());
    final animalsCard = find.byKey(const ValueKey('topic-animals'));
    await tester.ensureVisible(animalsCard);
    await tester.pumpAndSettle();
    await tester.tap(animalsCard);
    await tester.pumpAndSettle();

    expect(
      find.text('Animals selected. We will use it for your room.'),
      findsNothing,
    );

    final spaceCard = find.byKey(const ValueKey('topic-space'));
    await tester.ensureVisible(spaceCard);
    await tester.pumpAndSettle();
    await tester.tap(spaceCard);
    await tester.pumpAndSettle();

    expect(
      find.text('Space selected. We will use it for your room.'),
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
