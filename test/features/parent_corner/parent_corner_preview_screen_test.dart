import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nammaworld_young_explorers/app/nammaworld_app.dart';
import 'package:nammaworld_young_explorers/core/theme/app_theme.dart';
import 'package:nammaworld_young_explorers/features/parent_corner/presentation/parent_corner_preview_screen.dart';

void main() {
  testWidgets('Parent Corner opens from Welcome and returns with back', (
    tester,
  ) async {
    await tester.pumpWidget(const NammaWorldApp());

    final entry = find.byKey(const ValueKey('parent-corner-button'));
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();

    expect(find.text('Parent Corner'), findsWidgets);
    expect(find.text('UNDER PROGRESS'), findsOneWidget);
    expect(
      find.text(
        'Parent accounts, learning dashboards and parental controls are not '
        'available in this demo yet.',
      ),
      findsOneWidget,
    );
    expect(find.text('Child Safety'), findsOneWidget);
    expect(find.text('Learning Journey'), findsOneWidget);
    expect(find.text('Parent Resources'), findsOneWidget);
    expect(find.text('Parent Controls'), findsOneWidget);
    expect(find.text('COMING SOON'), findsNWidgets(4));

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('NammaWorld Young Explorers'), findsOneWidget);
    expect(find.byKey(const ValueKey('create-room-button')), findsOneWidget);
  });

  testWidgets('preview contains no dashboard data or active controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const ParentCornerPreviewScreen(),
      ),
    );

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(Slider), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('sessions completed'), findsNothing);
  });

  testWidgets('preview fits desktop and mobile browser widths', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;

    for (final size in [const Size(1280, 900), const Size(390, 844)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const ParentCornerPreviewScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.takeException(),
        isNull,
        reason: 'Parent Corner should not overflow at $size.',
      );
    }
  });
}
