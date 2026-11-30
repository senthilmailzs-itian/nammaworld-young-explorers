import 'package:material_ui/material_ui.dart';

import '../services/room_service.dart';
import 'room_waiting_screen.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key, required this.roomService});

  final RoomService roomService;

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roomCodeController = TextEditingController();
  final _nicknameController = TextEditingController();
  late final String _participantId;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _participantId = widget.roomService.newParticipantRequestId();
  }

  @override
  void dispose() {
    _roomCodeController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  void _joinRoom() {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final room = widget.roomService.joinRoom(
        roomCode: _roomCodeController.text,
        nickname: _nicknameController.text,
        participantId: _participantId,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => RoomWaitingScreen(
            room: room,
            participantId: _participantId,
            roomService: widget.roomService,
          ),
        ),
      );
    } on RoomServiceException catch (error) {
      setState(() {
        _errorMessage = error.message;
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Join a room'),
        leading: IconButton(
          key: const ValueKey('room-form-back'),
          tooltip: 'Back to welcome',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: constraints.maxWidth < 520 ? 20 : 32,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Enter your room details',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Ask the room creator for the code. Use a '
                              'temporary nickname, not personal details.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              key: const ValueKey('join-room-code-field'),
                              controller: _roomCodeController,
                              textCapitalization: TextCapitalization.characters,
                              textInputAction: TextInputAction.next,
                              maxLength: 10,
                              decoration: const InputDecoration(
                                labelText: 'Room code',
                                hintText: 'For example, ABC234',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if ((value ?? '').trim().isEmpty) {
                                  return 'Enter the room code.';
                                }
                                return null;
                              },
                              onChanged: (_) => _clearError(),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              key: const ValueKey('join-nickname-field'),
                              controller: _nicknameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              maxLength: 20,
                              decoration: const InputDecoration(
                                labelText: 'Temporary nickname',
                                hintText: 'For example, Star Friend',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final nickname = value?.trim() ?? '';
                                if (nickname.isEmpty ||
                                    nickname.runes.length > 20) {
                                  return 'Enter a nickname with 1 to 20 characters.';
                                }
                                return null;
                              },
                              onChanged: (_) => _clearError(),
                              onFieldSubmitted: (_) => _joinRoom(),
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 8),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  _errorMessage!,
                                  key: const ValueKey('join-room-error'),
                                  style: TextStyle(color: colorScheme.error),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              key: const ValueKey('submit-join-room'),
                              onPressed: _isSubmitting ? null : _joinRoom,
                              icon: const Icon(Icons.meeting_room_outlined),
                              label: Text(
                                _errorMessage == null
                                    ? 'Join room'
                                    : 'Try again',
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(54),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() => _errorMessage = null);
    }
  }
}
