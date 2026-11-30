import 'package:material_ui/material_ui.dart';

class TopicPreviewCard extends StatelessWidget {
  const TopicPreviewCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.isAvailable,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final Color accentColor;
  final bool isAvailable;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: isAvailable,
      enabled: isAvailable,
      selected: isSelected,
      label: isAvailable
          ? '$title topic preview'
          : '$title topic preview, coming soon',
      child: Material(
        color: isSelected
            ? accentColor.withValues(alpha: 0.1)
            : colorScheme.surface,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            color: isSelected ? accentColor : colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isAvailable ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: SizedBox(
                    width: 52,
                    height: 52,
                    child: Icon(icon, color: accentColor, size: 28),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                      if (!isAvailable) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Coming soon',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colorScheme.tertiary,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : isAvailable
                      ? Icons.arrow_forward_rounded
                      : Icons.schedule_rounded,
                  color: isSelected
                      ? accentColor
                      : isAvailable
                      ? colorScheme.outline
                      : colorScheme.tertiary,
                  size: 21,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
