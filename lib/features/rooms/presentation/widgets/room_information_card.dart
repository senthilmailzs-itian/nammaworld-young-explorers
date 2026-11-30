import 'package:material_ui/material_ui.dart';

import '../../models/discovery_room.dart';

class RoomInformationCard extends StatelessWidget {
  const RoomInformationCard({super.key, required this.room});

  final DiscoveryRoom room;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Room code',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            SelectableText(
              room.code,
              key: const ValueKey('room-code'),
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineLarge?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w800,
                letterSpacing: 5,
              ),
            ),
            const Divider(height: 28),
            _RoomDetail(label: 'Topic', value: room.topic),
            const SizedBox(height: 12),
            _RoomDetail(
              label: 'Children in room',
              value: '${room.childCount} of ${DiscoveryRoom.maximumChildren}',
            ),
            const SizedBox(height: 12),
            _RoomDetail(
              label: 'Seats available',
              value: '${room.availableSeats}',
            ),
            const SizedBox(height: 18),
            Text(
              'Children',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            for (final child in room.children)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(child.nickname)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoomDetail extends StatelessWidget {
  const _RoomDetail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
