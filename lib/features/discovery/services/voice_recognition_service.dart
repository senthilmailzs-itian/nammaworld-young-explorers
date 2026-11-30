import 'package:flutter/foundation.dart';

enum VoiceRecognitionStatus {
  idle,
  requestingPermission,
  listening,
  processing,
  transcriptReady,
  permissionDenied,
  unavailable,
  error,
}

class VoiceRecognitionState {
  const VoiceRecognitionState({
    required this.status,
    this.transcript = '',
    this.message,
  });

  final VoiceRecognitionStatus status;
  final String transcript;
  final String? message;
}

abstract class VoiceRecognitionService extends ChangeNotifier {
  VoiceRecognitionService({
    VoiceRecognitionState initialState = const VoiceRecognitionState(
      status: VoiceRecognitionStatus.idle,
    ),
  }) : _state = initialState;

  VoiceRecognitionState _state;

  VoiceRecognitionState get state => _state;

  bool get isSupported;

  Future<void> start({required String locale});

  void stop();

  void cancel();

  void reset();

  @protected
  void updateState(VoiceRecognitionState state) {
    _state = state;
    notifyListeners();
  }
}
