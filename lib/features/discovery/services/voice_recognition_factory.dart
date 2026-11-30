import 'voice_recognition_stub.dart'
    if (dart.library.js_interop) 'voice_recognition_web.dart'
    as platform;
import 'voice_recognition_service.dart';

VoiceRecognitionService createVoiceRecognitionService() {
  return platform.createVoiceRecognitionService();
}
