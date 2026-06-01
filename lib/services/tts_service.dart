import 'package:flutter_tts/flutter_tts.dart';
import 'package:ksi_translate/models/app_settings.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();

  Future<void> configure(AppSettings settings) async {
    await _tts.setLanguage(settings.ttsLanguageCode);
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
  }

  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}
