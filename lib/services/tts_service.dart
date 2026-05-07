import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  static final FlutterTts _tts = FlutterTts();
  static bool _isPlaying = false;

  static Future<void> init() async {
    await _tts.setLanguage('ur-PK');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      _isPlaying = false;
    });
  }

  static Future<void> speak(String text, {bool isUrdu = true}) async {
    await stop();
    if (isUrdu) {
      await _tts.setLanguage('ur-PK');
    } else {
      await _tts.setLanguage('en-US');
    }
    _isPlaying = true;
    await _tts.speak(text);
  }

  static Future<void> stop() async {
    _isPlaying = false;
    await _tts.stop();
  }

  static bool get isPlaying => _isPlaying;
}