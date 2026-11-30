import 'voice_recognition_service.dart';

VoiceRecognitionService createVoiceRecognitionService() {
  return UnsupportedVoiceRecognitionService();
}

class UnsupportedVoiceRecognitionService extends VoiceRecognitionService {
  UnsupportedVoiceRecognitionService()
    : super(
        initialState: const VoiceRecognitionState(
          status: VoiceRecognitionStatus.unavailable,
          message:
              'Voice input is unavailable in this app environment. You can '
              'type your idea instead.',
        ),
      );

  @override
  bool get isSupported => false;

  @override
  Future<void> start({required String locale}) async {
    updateState(
      const VoiceRecognitionState(
        status: VoiceRecognitionStatus.unavailable,
        message:
            'Voice input is unavailable in this app environment. You can '
            'type your idea instead.',
      ),
    );
  }

  @override
  void stop() {}

  @override
  void cancel() {}

  @override
  void reset() {
    updateState(
      const VoiceRecognitionState(
        status: VoiceRecognitionStatus.unavailable,
        message:
            'Voice input is unavailable in this app environment. You can '
            'type your idea instead.',
      ),
    );
  }
}
