import 'package:material_ui/material_ui.dart';

import '../../models/discovery_content.dart';
import '../../services/voice_recognition_service.dart';
import 'voice_response_controls.dart';

class ResponseEntryCard extends StatelessWidget {
  const ResponseEntryCard({
    super.key,
    required this.controller,
    required this.onSubmit,
    required this.errorMessage,
    required this.voiceService,
    required this.language,
  });

  final TextEditingController controller;
  final VoidCallback onSubmit;
  final String? errorMessage;
  final VoiceRecognitionService voiceService;
  final DiscoveryLanguage language;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VoiceResponseControls(
              service: voiceService,
              controller: controller,
              language: language,
            ),
            const SizedBox(height: 12),
            Text(
              'Share an idea in your own words. You can speak or type.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('discovery-response-field'),
              controller: controller,
              maxLength: 280,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSubmit(),
              decoration: const InputDecoration(
                labelText: 'Your idea',
                hintText: 'Type an idea or “Not sure yet”.',
                border: OutlineInputBorder(),
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 4),
              Semantics(
                liveRegion: true,
                child: Text(
                  errorMessage!,
                  style: TextStyle(color: colors.error),
                ),
              ),
            ],
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const ValueKey('submit-discovery-response'),
              onPressed: onSubmit,
              icon: const Icon(Icons.send_rounded),
              label: const Text('Share idea'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
