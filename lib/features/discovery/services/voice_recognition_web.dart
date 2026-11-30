import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'voice_recognition_service.dart';

@JS('window')
external JSObject get _window;

VoiceRecognitionService createVoiceRecognitionService() {
  return BrowserSpeechRecognitionService();
}

class BrowserSpeechRecognitionService extends VoiceRecognitionService {
  JSObject? _recognition;
  String _transcript = '';
  bool _cancelled = false;

  @override
  bool get isSupported => _recognitionConstructor() != null;

  @override
  Future<void> start({required String locale}) async {
    final constructor = _recognitionConstructor();
    if (constructor == null) {
      updateState(
        const VoiceRecognitionState(
          status: VoiceRecognitionStatus.unavailable,
          message:
              'Voice recognition is not supported in this browser. You can '
              'type your idea instead.',
        ),
      );
      return;
    }

    _cancelled = false;
    _transcript = '';
    updateState(
      const VoiceRecognitionState(
        status: VoiceRecognitionStatus.requestingPermission,
        message: 'Requesting microphone access. Choose Allow to speak.',
      ),
    );

    try {
      final recognition = constructor.callAsConstructor() as JSObject;
      _recognition = recognition;
      recognition.setProperty('lang'.toJS, locale.toJS);
      recognition.setProperty('continuous'.toJS, false.toJS);
      recognition.setProperty('interimResults'.toJS, true.toJS);
      recognition.setProperty('maxAlternatives'.toJS, 1.toJS);
      recognition.setProperty(
        'onstart'.toJS,
        (() {
          updateState(
            VoiceRecognitionState(
              status: VoiceRecognitionStatus.listening,
              transcript: _transcript,
              message: 'Listening. Speak now, then tap Stop.',
            ),
          );
        }).toJS,
      );
      recognition.setProperty(
        'onresult'.toJS,
        ((JSObject event) => _handleResult(event)).toJS,
      );
      recognition.setProperty(
        'onerror'.toJS,
        ((JSObject event) => _handleError(event)).toJS,
      );
      recognition.setProperty('onend'.toJS, (() => _handleEnd()).toJS);
      recognition.callMethod('start'.toJS);
    } catch (_) {
      updateState(
        VoiceRecognitionState(
          status: VoiceRecognitionStatus.error,
          transcript: _transcript,
          message:
              'Voice recognition could not start. Check microphone permission '
              'or use text input.',
        ),
      );
    }
  }

  void _handleResult(JSObject event) {
    final results = event.getProperty('results'.toJS) as JSObject;
    final length = (results.getProperty('length'.toJS) as JSNumber).toDartInt;
    final phrases = <String>[];
    var hasFinalResult = false;

    for (var index = 0; index < length; index++) {
      final result = results.getProperty(index.toString().toJS) as JSObject;
      final alternative = result.getProperty('0'.toJS) as JSObject;
      final phrase = (alternative.getProperty('transcript'.toJS) as JSString)
          .toDart
          .trim();
      if (phrase.isNotEmpty) {
        phrases.add(phrase);
      }
      hasFinalResult |=
          (result.getProperty('isFinal'.toJS) as JSBoolean).toDart;
    }

    _transcript = phrases.join(' ').trim();
    updateState(
      VoiceRecognitionState(
        status: hasFinalResult
            ? VoiceRecognitionStatus.processing
            : VoiceRecognitionStatus.listening,
        transcript: _transcript,
        message: hasFinalResult
            ? 'Finishing your transcript. You can edit it before sharing.'
            : 'Listening. Your words will appear here.',
      ),
    );
  }

  void _handleError(JSObject event) {
    final error = (event.getProperty('error'.toJS) as JSString).toDart;
    final denied = error == 'not-allowed' || error == 'service-not-allowed';
    updateState(
      VoiceRecognitionState(
        status: denied
            ? VoiceRecognitionStatus.permissionDenied
            : VoiceRecognitionStatus.error,
        transcript: _transcript,
        message: denied
            ? 'Microphone access was not allowed. You can try again or type '
                  'your idea.'
            : 'Voice recognition had a problem ($error). Your text is safe; '
                  'try again or type your idea.',
      ),
    );
  }

  void _handleEnd() {
    _recognition = null;
    if (_cancelled) {
      return;
    }
    if (state.status == VoiceRecognitionStatus.permissionDenied ||
        state.status == VoiceRecognitionStatus.error) {
      return;
    }
    updateState(
      VoiceRecognitionState(
        status: _transcript.isEmpty
            ? VoiceRecognitionStatus.error
            : VoiceRecognitionStatus.transcriptReady,
        transcript: _transcript,
        message: _transcript.isEmpty
            ? 'No words were recognized. Try again or type your idea.'
            : 'Transcript ready. Edit it if needed, then tap Share idea.',
      ),
    );
  }

  @override
  void stop() {
    final recognition = _recognition;
    if (recognition == null) {
      return;
    }
    updateState(
      VoiceRecognitionState(
        status: VoiceRecognitionStatus.processing,
        transcript: _transcript,
        message: 'Finishing your transcript.',
      ),
    );
    recognition.callMethod('stop'.toJS);
  }

  @override
  void cancel() {
    _cancelled = true;
    final recognition = _recognition;
    _recognition = null;
    if (recognition != null) {
      recognition.callMethod('abort'.toJS);
    }
    updateState(
      VoiceRecognitionState(
        status: VoiceRecognitionStatus.idle,
        transcript: _transcript,
        message: 'Listening stopped. Your transcript is kept for editing.',
      ),
    );
  }

  @override
  void reset() {
    cancel();
    _transcript = '';
    updateState(
      const VoiceRecognitionState(status: VoiceRecognitionStatus.idle),
    );
  }

  @override
  void dispose() {
    _cancelled = true;
    _recognition?.callMethod('abort'.toJS);
    _recognition = null;
    super.dispose();
  }
}

JSFunction? _recognitionConstructor() {
  final standard = _window.getProperty('SpeechRecognition'.toJS);
  if (standard != null) {
    return standard as JSFunction;
  }
  final prefixed = _window.getProperty('webkitSpeechRecognition'.toJS);
  return prefixed == null ? null : prefixed as JSFunction;
}
