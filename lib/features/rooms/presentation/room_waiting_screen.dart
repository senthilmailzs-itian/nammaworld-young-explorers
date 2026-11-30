import 'package:material_ui/material_ui.dart';

import '../../discovery/models/discovery_content.dart';
import '../../discovery/presentation/discovery_session_screen.dart';
import '../../discovery/services/discovery_session_service.dart';
import '../models/discovery_room.dart';
import '../services/room_service.dart';
import 'widgets/room_information_card.dart';

class RoomWaitingScreen extends StatefulWidget {
  const RoomWaitingScreen({
    super.key,
    required this.room,
    required this.participantId,
    required this.roomService,
  });

  final DiscoveryRoom room;
  final String participantId;
  final RoomService roomService;

  @override
  State<RoomWaitingScreen> createState() => _RoomWaitingScreenState();
}

class _RoomWaitingScreenState extends State<RoomWaitingScreen> {
  String? _errorMessage;

  void _leaveRoom() {
    try {
      widget.roomService.leaveRoom(
        roomCode: widget.room.code,
        participantId: widget.participantId,
      );
      Navigator.of(context).pop();
    } on RoomServiceException catch (error) {
      setState(() => _errorMessage = error.message);
    }
  }

  void _startDiscovery() {
    final service = DiscoverySessionService();
    try {
      final session = service.startSession(
        room: widget.room,
        language: DiscoveryLanguage.english,
      );
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              DiscoverySessionScreen(session: session, sessionService: service),
        ),
      );
    } on DiscoverySessionException catch (error) {
      setState(() => _errorMessage = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final room = widget.room;
    final isReady = room.isReadyForFutureSession;
    final hasDiscoveryContent = room.topic.trim().toLowerCase() == 'space';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Room waiting area'),
        leading: IconButton(
          tooltip: 'Back to welcome and keep this room open',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < 520 ? 16 : 32,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Your room is open',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isReady
                            ? 'There are enough children for a future '
                                  'discovery session.'
                            : 'Waiting for one more child to join.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 20),
                      RoomInformationCard(room: room),
                      const SizedBox(height: 16),
                      if (hasDiscoveryContent)
                        FilledButton.icon(
                          key: const ValueKey('start-discovery-button'),
                          onPressed: isReady ? _startDiscovery : null,
                          icon: const Icon(Icons.explore_rounded),
                          label: Text(
                            isReady
                                ? 'Start Venus discovery'
                                : 'Waiting for one more child',
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(54),
                          ),
                        )
                      else
                        Card(
                          color: colorScheme.secondaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(
                              '${room.topic} discovery is coming soon. '
                              'Space is the only discovery available in this '
                              'demo.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Card(
                        color: colorScheme.tertiaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: colorScheme.onTertiaryContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Local demo only. This room is not shared '
                                  'across devices and disappears when the app '
                                  'is restarted.',
                                  style: TextStyle(
                                    color: colorScheme.onTertiaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Create a room on this app, return to welcome, and '
                        'join with another temporary nickname to try the '
                        'local flow.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 12),
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colorScheme.error),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        key: const ValueKey('leave-room-button'),
                        onPressed: _leaveRoom,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Leave room'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
