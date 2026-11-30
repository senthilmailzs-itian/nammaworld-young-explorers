import 'package:material_ui/material_ui.dart';

enum RoomEntryAction { create, join }

extension RoomEntryActionDetails on RoomEntryAction {
  String get title {
    return switch (this) {
      RoomEntryAction.create => 'Create a room',
      RoomEntryAction.join => 'Join a room',
    };
  }

  String get explanation {
    return switch (this) {
      RoomEntryAction.create =>
        'Room creation is coming in Phase 3. This preview does not create a room or room code yet.',
      RoomEntryAction.join =>
        'Joining a room, including room-code checks and nickname entry, is planned for Phase 3. No room is joined here.',
    };
  }

  IconData get icon {
    return switch (this) {
      RoomEntryAction.create => Icons.add_circle_outline_rounded,
      RoomEntryAction.join => Icons.meeting_room_outlined,
    };
  }
}

class RoomEntryPlaceholderScreen extends StatelessWidget {
  const RoomEntryPlaceholderScreen({
    super.key,
    required this.action,
  });

  final RoomEntryAction action;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NammaWorld'),
        leading: IconButton(
          key: const ValueKey('placeholder-back'),
          tooltip: 'Back to welcome',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      action.icon,
                      size: 36,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    action.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    action.explanation,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 28),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Back to welcome'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
