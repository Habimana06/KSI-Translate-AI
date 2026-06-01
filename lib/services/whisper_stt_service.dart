import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:ksi_translate/models/app_settings.dart';

/// Optional OpenAI Whisper HTTP API. Use when [AppSettings.whisperApiKey] is set.
class WhisperSttService {
  static const _url = 'https://api.openai.com/v1/audio/transcriptions';

  Future<String?> transcribeFile({
    required File audioFile,
    required String apiKey,
    String language = 'rw',
  }) async {
    if (apiKey.isEmpty) return null;
    final request = http.MultipartRequest('POST', Uri.parse(_url));
    request.headers['Authorization'] = 'Bearer $apiKey';
    request.fields['model'] = 'whisper-1';
    request.fields['language'] = language;
    request.files.add(await http.MultipartFile.fromPath('file', audioFile.path));
    final streamed = await request.send();
    final body = await streamed.stream.bytesToString();
    if (streamed.statusCode != 200) {
      throw Exception('Whisper error ${streamed.statusCode}: $body');
    }
    final map = jsonDecode(body) as Map<String, dynamic>;
    return map['text'] as String?;
  }
}
