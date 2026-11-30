import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/rooms/data/local_room_service.dart';
import '../features/rooms/services/room_service.dart';
import '../features/welcome/presentation/welcome_screen.dart';

class NammaWorldApp extends StatefulWidget {
  const NammaWorldApp({super.key, this.roomService});

  final RoomService? roomService;

  @override
  State<NammaWorldApp> createState() => _NammaWorldAppState();
}

class _NammaWorldAppState extends State<NammaWorldApp> {
  late final RoomService _roomService =
      widget.roomService ?? LocalRoomService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NammaWorld Young Explorers',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: WelcomeScreen(roomService: _roomService),
    );
  }
}
