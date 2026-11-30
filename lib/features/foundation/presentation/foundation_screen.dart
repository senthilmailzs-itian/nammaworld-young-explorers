import 'package:material_ui/material_ui.dart';

class FoundationScreen extends StatelessWidget {
  const FoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Text('NammaWorld Young Explorers'),
        ),
      ),
    );
  }
}
