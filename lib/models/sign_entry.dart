class SignEntry {
  const SignEntry({
    required this.id,
    required this.wordKinyarwanda,
    required this.wordEnglish,
    required this.animationName,
    required this.category,
  });

  final String id;
  final String wordKinyarwanda;
  final String wordEnglish;
  final String animationName;
  final String category;

  factory SignEntry.fromJson(Map<String, dynamic> json) {
    return SignEntry(
      id: json['id'] as String,
      wordKinyarwanda: json['word_kinyarwanda'] as String,
      wordEnglish: json['word_english'] as String,
      animationName: json['animation_name'] as String,
      category: json['category'] as String? ?? 'general',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'word_kinyarwanda': wordKinyarwanda,
        'word_english': wordEnglish,
        'animation_name': animationName,
        'category': category,
      };
}
