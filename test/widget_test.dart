import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nammaworld_young_explorers/app/nammaworld_app.dart';

void main() {
  testWidgets('renders the NammaWorld foundation screen', (tester) async {
    await tester.pumpWidget(const NammaWorldApp());

    expect(find.text('NammaWorld Young Explorers'), findsOneWidget);
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
