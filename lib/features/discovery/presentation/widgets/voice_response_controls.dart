import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../models/discovery_content.dart';
import '../../services/voice_recognition_service.dart';

class VoiceResponseControls extends StatefulWidget {
  const VoiceResponseControls({
    super.key,
    required this.service,
    required this.controller,
    required this.language,
  });

  final VoiceRecognitionService service;
  final TextEditingController controller;
  final DiscoveryLanguage language;

  @override
  State<VoiceResponseControls> createState() => _VoiceResponseControlsState();
}

class _VoiceResponseControlsState extends State<VoiceResponseControls> {
  String _textBeforeAttempt = '';
  String _lastAppliedTranscript = '';

  @override
  void initState() {
    super.initState();
    widget.service.addListener(_applyTranscript);
  }

  @override
  void didUpdateWidget(covariant VoiceResponseControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service != widget.service) {
      oldWidget.service.removeListener(_applyTranscript);
      oldWidget.service.cancel();
      widget.service.addListener(_applyTranscript);
    }
  }

  @override
  void dispose() {
    widget.service.removeListener(_applyTranscript);
    if (_isActive(widget.service.state.status)) {
      widget.service.cancel();
    }
    super.dispose();
  }

  void _applyTranscript() {
    final transcript = widget.service.state.transcript;
    if (transcript.isEmpty || transcript == _lastAppliedTranscript) {
      return;
    }
    _lastAppliedTranscript = transcript;
    final text = _joinText(_textBeforeAttempt, transcript);
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _start() {
    final locale = _localeFor(widget.language);
    if (locale == null) {
      return;
    }
    _textBeforeAttempt = widget.controller.text.trim();
    _lastAppliedTranscript = '';
    unawaited(widget.service.start(locale: locale));
  }

  void _stop() => widget.service.stop();

  void _cancel() => widget.service.cancel();

  @override
  Widget build(BuildContext context) {
    final locale = _localeFor(widget.language);

    return AnimatedBuilder(
      animation: widget.service,
      builder: (context, _) {
        final state = widget.service.state;
        final colors = Theme.of(context).colorScheme;
        final active = _isActive(state.status);
        final unavailable =
            !widget.service.isSupported ||
            locale == null ||
            state.status == VoiceRecognitionStatus.unavailable;

        return Card(
          color: colors.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (unavailable)
                  Text(
                    locale == null
                        ? 'Tanglish voice recognition is experimental and '
                              'isn’t enabled here. Please use text input.'
                        : state.message ??
                              'Voice recognition is unavailable in this '
                                  'browser. Please use text input.',
                  )
                else ...[
                  Row(
                    children: [
                      Icon(
                        active
                            ? Icons.graphic_eq_rounded
                            : Icons.mic_none_rounded,
                        color: active ? colors.primary : colors.onSurface,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            state.message ?? _statusLabel(state.status),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (state.status == VoiceRecognitionStatus.idle)
                    FilledButton.icon(
                      key: const ValueKey('start-voice-input'),
                      onPressed: _start,
                      icon: const Icon(Icons.mic_rounded),
                      label: const Text('Speak your idea'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    )
                  else if (active)
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            key: const ValueKey('stop-voice-input'),
                            onPressed:
                                state.status ==
                                    VoiceRecognitionStatus.requestingPermission
                                ? null
                                : _stop,
                            icon: const Icon(Icons.stop_circle_outlined),
                            label: Text(
                              state.status == VoiceRecognitionStatus.listening
                                  ? 'Stop listening'
                                  : 'Finishing',
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          key: const ValueKey('cancel-voice-input'),
                          onPressed: _cancel,
                          child: const Text('Cancel'),
                        ),
                      ],
                    )
                  else
                    OutlinedButton.icon(
                      key: const ValueKey('retry-voice-input'),
                      onPressed: _start,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try voice again'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  if (state.status ==
                      VoiceRecognitionStatus.requestingPermission)
                    const LinearProgressIndicator(),
                  if (state.status == VoiceRecognitionStatus.processing)
                    const LinearProgressIndicator(),
                  const SizedBox(height: 8),
                  Text(
                    'Your edited text is submitted only when you tap Share '
                    'idea. Browser speech services may process audio according '
                    'to their provider; this app does not save audio recordings.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

String? _localeFor(DiscoveryLanguage language) => switch (language) {
  DiscoveryLanguage.english => 'en-IN',
  DiscoveryLanguage.tamil => 'ta-IN',
  DiscoveryLanguage.tanglish => null,
};

bool _isActive(VoiceRecognitionStatus status) =>
    status == VoiceRecognitionStatus.requestingPermission ||
    status == VoiceRecognitionStatus.listening ||
    status == VoiceRecognitionStatus.processing;

String _statusLabel(VoiceRecognitionStatus status) => switch (status) {
  VoiceRecognitionStatus.idle => 'Microphone is off.',
  VoiceRecognitionStatus.requestingPermission =>
    'Requesting microphone permission.',
  VoiceRecognitionStatus.listening => 'Listening.',
  VoiceRecognitionStatus.processing => 'Processing recognition result.',
  VoiceRecognitionStatus.transcriptReady =>
    'Transcript ready. Edit it before sharing.',
  VoiceRecognitionStatus.permissionDenied =>
    'Microphone permission was denied. You can type instead.',
  VoiceRecognitionStatus.unavailable =>
    'Voice recognition is unavailable. You can type instead.',
  VoiceRecognitionStatus.error =>
    'Voice recognition had an error. You can retry or type instead.',
};

String _joinText(String first, String second) {
  if (first.isEmpty) {
    return second;
  }
  if (second.isEmpty) {
    return first;
  }
  return '$first $second';
}
