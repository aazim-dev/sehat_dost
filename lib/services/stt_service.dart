import 'package:speech_to_text/speech_to_text.dart';

class SttService {
  static final SpeechToText _speech = SpeechToText();
  static bool _isAvailable = false;

  static Future<bool> init() async {
    _isAvailable = await _speech.initialize(
      onError: (error) => print('STT Error: $error'),
      onStatus: (status) => print('STT Status: $status'),
    );
    return _isAvailable;
  }

  static bool get isAvailable => _isAvailable;
  static bool get isListening => _speech.isListening;

  static Future<void> listen({
    required Function(String text) onResult,
    bool isUrdu = true,
  }) async {
    if (!_isAvailable) return;

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          onResult(result.recognizedWords);
        }
      },
      localeId: isUrdu ? 'ur_PK' : 'en_US',
      listenFor: const Duration(seconds: 10),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
    );
  }

  static Future<void> stop() async {
    await _speech.stop();
  }

  static Future<void> cancel() async {
    await _speech.cancel();
  }
}