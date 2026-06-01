class PhraseEntry {
  const PhraseEntry({
    required this.id,
    required this.phraseKinyarwanda,
    required this.phraseEnglish,
    required this.tokens,
    required this.category,
    required this.offlineAvailable,
  });

  final String id;
  final String phraseKinyarwanda;
  final String phraseEnglish;
  final List<String> tokens;
  final String category;
  final bool offlineAvailable;

  factory PhraseEntry.fromJson(Map<String, dynamic> json) {
    final raw = json['tokens'];
    final tokens = (raw as List<dynamic>).map((e) => e as String).toList();
    return PhraseEntry(
      id: json['id'] as String,
      phraseKinyarwanda: json['phrase_kinyarwanda'] as String,
      phraseEnglish: json['phrase_english'] as String,
      tokens: tokens,
      category: json['category'] as String? ?? 'general',
      offlineAvailable: json['offline_available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'phrase_kinyarwanda': phraseKinyarwanda,
        'phrase_english': phraseEnglish,
        'tokens': tokens,
        'category': category,
        'offline_available': offlineAvailable,
      };
}
