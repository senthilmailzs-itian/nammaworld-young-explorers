import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/welcome/presentation/welcome_screen.dart';

class NammaWorldApp extends StatelessWidget {
  const NammaWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NammaWorld Young Explorers',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const WelcomeScreen(),
    );
  }
}
