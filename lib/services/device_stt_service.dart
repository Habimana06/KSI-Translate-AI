import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// On-device speech recognition (Google / Apple). Kinyarwanda may fall back per OS.
class DeviceSttService {
  final stt.SpeechToText _speech = stt.SpeechToText();

  Future<bool> init() => _speech.initialize(
        onError: (e) => debugPrint('STT error: $e'),
        onStatus: (s) => debugPrint('STT status: $s'),
      );

  bool get isListening => _speech.isListening;

  Future<void> stop() => _speech.stop();

  Future<void> cancel() => _speech.cancel();

  /// [localeId] e.g. `rw_RW`, `en_US`
  Future<void> listen({
    required String localeId,
    required void Function(String text) onResult,
  }) async {
    await _speech.listen(
      localeId: localeId,
      onResult: (r) {
        if (r.recognizedWords.isNotEmpty) onResult(r.recognizedWords);
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      onSoundLevelChange: (_) {},
      listenOptions: stt.SpeechListenOptions(
        listenMode: stt.ListenMode.dictation,
        cancelOnError: true,
        partialResults: true,
      ),
    );
  }
}
