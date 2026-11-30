import 'package:material_ui/material_ui.dart';

import '../../rooms/presentation/create_room_screen.dart';
import '../../rooms/presentation/join_room_screen.dart';
import '../../rooms/services/room_service.dart';
import '../../parent_corner/presentation/parent_corner_preview_screen.dart';
import 'widgets/topic_preview_card.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.roomService});

  final RoomService roomService;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  static const _topics = [
    _TopicPreview(
      id: 'space',
      title: 'Space',
      description: 'Planets, stars, and the universe.',
      icon: Icons.rocket_launch_rounded,
      accentColor: Color(0xFF5967B2),
      isAvailable: true,
    ),
    _TopicPreview(
      id: 'animals',
      title: 'Animals',
      description: 'Amazing creatures and how they live.',
      icon: Icons.pets_rounded,
      accentColor: Color(0xFFBC6C35),
      isAvailable: false,
    ),
    _TopicPreview(
      id: 'science',
      title: 'Amazing Science',
      description: 'Everyday questions and surprising ideas.',
      icon: Icons.science_rounded,
      accentColor: Color(0xFF27836A),
      isAvailable: false,
    ),
  ];

  String? _selectedTopic;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 680;
            final topicColumns = switch (constraints.maxWidth) {
              < 520 => 1,
              < 850 => 2,
              _ => 3,
            };
            final selectedTopic = _selectedTopic;

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isCompact ? 20 : 40,
                      vertical: 28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBrandHeader(context),
                        const SizedBox(height: 28),
                        _buildIntroduction(context, isCompact),
                        const SizedBox(height: 20),
                        _buildRoomActions(context, isCompact),
                        const SizedBox(height: 34),
                        Text(
                          'Pick a world to wonder about',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Choose a topic to see what we could explore together.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _topics.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: topicColumns,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                                mainAxisExtent: 150,
                              ),
                          itemBuilder: (context, index) {
                            final topic = _topics[index];
                            return TopicPreviewCard(
                              key: ValueKey('topic-${topic.id}'),
                              title: topic.title,
                              description: topic.description,
                              icon: topic.icon,
                              accentColor: topic.accentColor,
                              isAvailable: topic.isAvailable,
                              isSelected: selectedTopic == topic.title,
                              onTap: () {
                                if (!topic.isAvailable) {
                                  return;
                                }
                                setState(() {
                                  _selectedTopic = topic.title;
                                });
                              },
                            );
                          },
                        ),
                        if (selectedTopic != null) ...[
                          const SizedBox(height: 14),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              '$selectedTopic selected. We will use it for '
                              'your room.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 28),
                        Text(
                          'A friendly place to get curious, together.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const ValueKey('parent-corner-button'),
                          onPressed: _openParentCorner,
                          icon: const Icon(Icons.family_restroom_rounded),
                          label: const Text('Parent Corner'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(220, 48),
                          ),
                        ),
                      ],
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

  Widget _buildBrandHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        CircleAvatar(
          radius: 23,
          backgroundColor: colorScheme.primaryContainer,
          child: Icon(
            Icons.explore_rounded,
            color: colorScheme.primary,
            size: 25,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'NammaWorld Young Explorers',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 680)
          Text(
            'Tamil  ·  Tanglish  ·  English',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
      ],
    );
  }

  Widget _buildIntroduction(BuildContext context, bool isCompact) {
    final colorScheme = Theme.of(context).colorScheme;
    final textAlignment = isCompact ? TextAlign.center : TextAlign.left;
    final crossAxisAlignment = isCompact
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;

    return Container(
      padding: EdgeInsets.all(isCompact ? 24 : 36),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: crossAxisAlignment,
        children: [
          Icon(
            Icons.auto_awesome_rounded,
            color: colorScheme.onPrimary,
            size: 30,
          ),
          const SizedBox(height: 14),
          Text(
            'Little Voices. Big Discoveries.',
            textAlign: textAlignment,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Curiosity is better together.',
            textAlign: textAlignment,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 570),
            child: Text(
              'Explore big questions, share your ideas, and discover '
              'something wonderful with friends.',
              textAlign: textAlignment,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: colorScheme.onPrimary.withValues(alpha: 0.92),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomActions(BuildContext context, bool isCompact) {
    final createButton = FilledButton.icon(
      key: const ValueKey('create-room-button'),
      onPressed: () => _openCreateRoom(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Create a room'),
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
    );
    final joinButton = OutlinedButton.icon(
      key: const ValueKey('join-room-button'),
      onPressed: () => _openJoinRoom(context),
      icon: const Icon(Icons.meeting_room_outlined),
      label: const Text('Join a room'),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
      ),
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [createButton, const SizedBox(height: 10), joinButton],
      );
    }

    return Row(
      children: [
        Expanded(child: createButton),
        const SizedBox(width: 14),
        Expanded(child: joinButton),
      ],
    );
  }

  void _openCreateRoom(BuildContext context) {
    final topic = _selectedTopic;
    if (topic == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Pick a topic before creating a room.')),
        );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            CreateRoomScreen(topic: topic, roomService: widget.roomService),
      ),
    );
  }

  void _openJoinRoom(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => JoinRoomScreen(roomService: widget.roomService),
      ),
    );
  }

  void _openParentCorner() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const ParentCornerPreviewScreen(),
      ),
    );
  }
}

class _TopicPreview {
  const _TopicPreview({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.isAvailable,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final bool isAvailable;
}
