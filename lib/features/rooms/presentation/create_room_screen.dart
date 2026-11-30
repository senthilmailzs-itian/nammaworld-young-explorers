import 'package:material_ui/material_ui.dart';

import '../services/room_service.dart';
import 'room_waiting_screen.dart';

class CreateRoomScreen extends StatefulWidget {
  const CreateRoomScreen({
    super.key,
    required this.topic,
    required this.roomService,
  });

  final String topic;
  final RoomService roomService;

  @override
  State<CreateRoomScreen> createState() => _CreateRoomScreenState();
}

class _CreateRoomScreenState extends State<CreateRoomScreen> {
  final _formKey = GlobalKey<FormState>();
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
    _nicknameController.dispose();
    super.dispose();
  }

  void _createRoom() {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final room = widget.roomService.createRoom(
        topic: widget.topic,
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
        title: const Text('Create a room'),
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
                              'Start a discovery room',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Choose a temporary nickname. Do not enter '
                              'your real name or contact details.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    color: colorScheme.primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'Topic: ${widget.topic}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              key: const ValueKey('create-nickname-field'),
                              controller: _nicknameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              maxLength: 20,
                              decoration: const InputDecoration(
                                labelText: 'Temporary nickname',
                                hintText: 'For example, Sky Explorer',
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
                              onChanged: (_) {
                                if (_errorMessage != null) {
                                  setState(() => _errorMessage = null);
                                }
                              },
                              onFieldSubmitted: (_) => _createRoom(),
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 8),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  _errorMessage!,
                                  key: const ValueKey('create-room-error'),
                                  style: TextStyle(color: colorScheme.error),
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              key: const ValueKey('submit-create-room'),
                              onPressed: _isSubmitting ? null : _createRoom,
                              icon: const Icon(Icons.add_rounded),
                              label: Text(
                                _errorMessage == null
                                    ? 'Create room'
                                    : 'Try again',
                              ),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(54),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Rooms are local demo data in this app session.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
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
}
