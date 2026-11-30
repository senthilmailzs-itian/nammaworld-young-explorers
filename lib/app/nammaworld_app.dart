import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/foundation/presentation/foundation_screen.dart';

class NammaWorldApp extends StatelessWidget {
  const NammaWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NammaWorld Young Explorers',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const FoundationScreen(),
    );
  }
}
