import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ksi_translate/bootstrap.dart';
import 'package:ksi_translate/models/app_settings.dart';
import 'package:ksi_translate/services/device_stt_service.dart';
import 'package:ksi_translate/services/local_storage_service.dart';
import 'package:ksi_translate/services/nlp_service.dart';
import 'package:ksi_translate/services/sign_catalog_service.dart';
import 'package:ksi_translate/services/sign_recognition_service.dart';
import 'package:ksi_translate/services/tts_service.dart';
import 'package:ksi_translate/services/unity_bridge_service.dart';
import 'package:ksi_translate/services/whisper_stt_service.dart';

final localStorageProvider = Provider<LocalStorageService>((ref) => appStorage);

final ttsServiceProvider = Provider<TtsService>((ref) {
  final tts = TtsService();
  ref.onDispose(() => tts.stop());
  return tts;
});

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  return AppSettingsNotifier(
    ref.watch(localStorageProvider),
    ref.watch(ttsServiceProvider),
  );
});

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier(this._storage, this._tts) : super(_storage.loadSettings()) {
    _tts.configure(state);
  }

  final LocalStorageService _storage;
  final TtsService _tts;

  Future<void> update(AppSettings next) async {
    state = next;
    await _storage.saveSettings(next);
    await _tts.configure(next);
  }

  TtsService get tts => _tts;
}

final signCatalogProvider = Provider<SignCatalogService>((ref) {
  return SignCatalogService(ref.watch(localStorageProvider));
});

final nlpProvider = Provider<NlpService>((ref) => NlpService());

final unityBridgeProvider = Provider<UnityBridgeService>((ref) => UnityBridgeService());

final deviceSttProvider = Provider<DeviceSttService>((ref) => DeviceSttService());

final whisperProvider = Provider<WhisperSttService>((ref) => WhisperSttService());

final signRecognitionProvider = Provider<SignRecognitionService>((ref) {
  final catalog = ref.watch(signCatalogProvider);
  return SignRecognitionService(labels: catalog.allSigns());
});
