import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ksi_translate/models/app_settings.dart';
import 'package:ksi_translate/models/phrase_entry.dart';
import 'package:ksi_translate/models/sign_entry.dart';

class LocalStorageService {
  static const _boxSettings = 'settings';
  static const _boxSigns = 'signs';
  static const _boxPhrases = 'phrases';
  static const _keyAppSettings = 'app_settings';
  static const _keySeeded = 'seeded_v1';

  /// Use [hivePath] in tests (calls [Hive.init] only). Otherwise uses [Hive.initFlutter].
  Future<void> init({String? hivePath}) async {
    if (hivePath != null) {
      Hive.init(hivePath);
    } else {
      await Hive.initFlutter();
    }
    await Hive.openBox<dynamic>(_boxSettings);
    await Hive.openBox<dynamic>(_boxSigns);
    await Hive.openBox<dynamic>(_boxPhrases);
    await _seedIfNeeded();
  }

  Future<void> _seedIfNeeded() async {
    final settings = Hive.box<dynamic>(_boxSettings);
    if (settings.get(_keySeeded) == true) return;

    final signsJson = await rootBundle.loadString('assets/data/seed_signs.json');
    final phrasesJson = await rootBundle.loadString('assets/data/seed_phrases.json');
    final signs = (jsonDecode(signsJson) as List<dynamic>)
        .map((e) => SignEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final phrases = (jsonDecode(phrasesJson) as List<dynamic>)
        .map((e) => PhraseEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final signBox = Hive.box<dynamic>(_boxSigns);
    for (final s in signs) {
      await signBox.put(s.id, jsonEncode(s.toJson()));
    }
    final phraseBox = Hive.box<dynamic>(_boxPhrases);
    for (final p in phrases) {
      await phraseBox.put(p.id, jsonEncode(p.toJson()));
    }
    await settings.put(_keySeeded, true);
  }

  AppSettings loadSettings() {
    final box = Hive.box<dynamic>(_boxSettings);
    final raw = box.get(_keyAppSettings);
    if (raw is Map) return AppSettings.fromMap(raw);
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings s) async {
    final box = Hive.box<dynamic>(_boxSettings);
    await box.put(_keyAppSettings, s.toMap());
  }

  List<SignEntry> loadSigns() {
    final box = Hive.box<dynamic>(_boxSigns);
    final out = <SignEntry>[];
    for (final key in box.keys) {
      final v = box.get(key);
      if (v is String) {
        try {
          out.add(SignEntry.fromJson(jsonDecode(v) as Map<String, dynamic>));
        } catch (_) {}
      }
    }
    out.sort((a, b) => a.wordKinyarwanda.compareTo(b.wordKinyarwanda));
    return out;
  }

  Future<void> upsertSign(SignEntry s) async {
    final box = Hive.box<dynamic>(_boxSigns);
    await box.put(s.id, jsonEncode(s.toJson()));
  }

  List<PhraseEntry> loadPhrases() {
    final box = Hive.box<dynamic>(_boxPhrases);
    final out = <PhraseEntry>[];
    for (final key in box.keys) {
      final v = box.get(key);
      if (v is String) {
        try {
          out.add(PhraseEntry.fromJson(jsonDecode(v) as Map<String, dynamic>));
        } catch (_) {}
      }
    }
    return out;
  }

  Future<void> upsertPhrase(PhraseEntry p) async {
    final box = Hive.box<dynamic>(_boxPhrases);
    await box.put(p.id, jsonEncode(p.toJson()));
  }

  Future<void> clearCache() async {
    await Hive.box<dynamic>(_boxSigns).clear();
    await Hive.box<dynamic>(_boxPhrases).clear();
    await Hive.box<dynamic>(_boxSettings).delete(_keySeeded);
    await _seedIfNeeded();
  }
}
