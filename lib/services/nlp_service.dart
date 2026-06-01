/// Normalizes free text into sign-oriented tokens (Kinyarwanda + English friendly).
class NlpService {
  static const _fillers = {
    'na', 'ari', 'ko', 'se', 'rero', 'ubu', 'aho', 'noneho', 'kandi',
    'the', 'a', 'an', 'is', 'are', 'was', 'were', 'to', 'of', 'in', 'on',
    'for', 'with', 'it', 'that', 'this', 'uh', 'um',
  };

  /// Example: "Ndashaka kujya kwa muganga ejo." → ["Ndashaka","Kujya","KwaMuganga","Ejo"]
  List<String> normalizeToSignTokens(String input) {
    var text = input.trim();
    if (text.isEmpty) return [];

    text = text.replaceAll(RegExp(r'[.!?,:;]+'), ' ');
    text = text.replaceAll(RegExp(r'\s+'), ' ');
    final words = text
        .split(' ')
        .map((w) => w.trim())
        .where((w) => w.isNotEmpty)
        .toList();

    final lowered = words.map((w) => w.toLowerCase()).toList();
    final kept = <String>[];
    for (var i = 0; i < words.length; i++) {
      if (_fillers.contains(lowered[i])) continue;
      kept.add(words[i]);
    }

    return _mergeCompounds(kept.map(_toSignCase).toList());
  }

  String _toSignCase(String word) {
    if (word.isEmpty) return word;
    final first = word[0].toUpperCase();
    final rest = word.length > 1 ? word.substring(1).toLowerCase() : '';
    return '$first$rest';
  }

  List<String> _mergeCompounds(List<String> tokens) {
    if (tokens.isEmpty) return tokens;
    final out = <String>[];
    var i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      final next = i + 1 < tokens.length ? tokens[i + 1] : null;
      if (next != null &&
          t.toLowerCase() == 'kwa' &&
          next.isNotEmpty) {
        out.add('Kwa${next[0].toUpperCase()}${next.substring(1).toLowerCase()}');
        i += 2;
        continue;
      }
      if (next != null &&
          t.toLowerCase() == 'hamagara' &&
          next.toLowerCase() == 'ambulance') {
        out.add('HamagaraAmbulance');
        i += 2;
        continue;
      }
      if (next != null &&
          t.toLowerCase() == 'hamagara' &&
          next.toLowerCase() == 'police') {
        out.add('HamagaraPolice');
        i += 2;
        continue;
      }
      out.add(t);
      i++;
    }
    return out;
  }

  /// Long sentences → chunks of at most [maxTokens] for calmer signing pace.
  List<List<String>> chunkTokens(List<String> tokens, {int maxTokens = 4}) {
    if (tokens.isEmpty) return [];
    final out = <List<String>>[];
    for (var i = 0; i < tokens.length; i += maxTokens) {
      final end = i + maxTokens > tokens.length ? tokens.length : i + maxTokens;
      out.add(tokens.sublist(i, end));
    }
    return out;
  }
}
