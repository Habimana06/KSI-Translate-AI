import 'package:ksi_translate/models/sign_entry.dart';
import 'package:ksi_translate/services/local_storage_service.dart';

class SignCatalogService {
  SignCatalogService(this._storage);

  final LocalStorageService _storage;

  List<SignEntry> allSigns() => _storage.loadSigns();

  /// Maps a token to Unity animation clip name; falls back to token if unknown.
  String resolveAnimationName(String token) {
    final signs = allSigns();
    final t = token.trim();
    if (t.isEmpty) return token;
    final lower = t.toLowerCase();
    for (final s in signs) {
      if (s.wordKinyarwanda.toLowerCase() == lower ||
          s.wordEnglish.toLowerCase() == lower ||
          s.animationName.toLowerCase() == lower) {
        return s.animationName;
      }
    }
    // Common emergency composites from NLP
    if (t == 'HamagaraAmbulance') return 'Ambulance';
    if (t == 'HamagaraPolice') return 'Police';
    if (t == 'KwaMuganga') return 'Muganga';
    return t;
  }

  List<String> tokensToAnimations(List<String> tokens) =>
      tokens.map(resolveAnimationName).toList();

  SignEntry? findByAnimation(String animation) {
    final lower = animation.toLowerCase();
    for (final s in allSigns()) {
      if (s.animationName.toLowerCase() == lower) return s;
    }
    return null;
  }
}
