enum AppLanguage { kinyarwanda, english }

class AppSettings {
  const AppSettings({
    this.uiLanguage = AppLanguage.kinyarwanda,
    this.sttLanguageCode = 'rw_RW',
    this.ttsLanguageCode = 'rw-RW',
    this.whisperApiKey = '',
    this.highContrast = false,
    this.reduceMotion = false,
    this.isAdmin = false,
  });

  final AppLanguage uiLanguage;
  final String sttLanguageCode;
  final String ttsLanguageCode;
  final String whisperApiKey;
  final bool highContrast;
  final bool reduceMotion;
  final bool isAdmin;

  AppSettings copyWith({
    AppLanguage? uiLanguage,
    String? sttLanguageCode,
    String? ttsLanguageCode,
    String? whisperApiKey,
    bool? highContrast,
    bool? reduceMotion,
    bool? isAdmin,
  }) {
    return AppSettings(
      uiLanguage: uiLanguage ?? this.uiLanguage,
      sttLanguageCode: sttLanguageCode ?? this.sttLanguageCode,
      ttsLanguageCode: ttsLanguageCode ?? this.ttsLanguageCode,
      whisperApiKey: whisperApiKey ?? this.whisperApiKey,
      highContrast: highContrast ?? this.highContrast,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      isAdmin: isAdmin ?? this.isAdmin,
    );
  }

  Map<String, dynamic> toMap() => {
        'uiLanguage': uiLanguage.name,
        'sttLanguageCode': sttLanguageCode,
        'ttsLanguageCode': ttsLanguageCode,
        'whisperApiKey': whisperApiKey,
        'highContrast': highContrast,
        'reduceMotion': reduceMotion,
        'isAdmin': isAdmin,
      };

  static AppSettings fromMap(Map<dynamic, dynamic> map) {
    AppLanguage lang = AppLanguage.kinyarwanda;
    final raw = map['uiLanguage'] as String?;
    if (raw == AppLanguage.english.name) lang = AppLanguage.english;
    return AppSettings(
      uiLanguage: lang,
      sttLanguageCode: map['sttLanguageCode'] as String? ?? 'rw_RW',
      ttsLanguageCode: map['ttsLanguageCode'] as String? ?? 'rw-RW',
      whisperApiKey: map['whisperApiKey'] as String? ?? '',
      highContrast: map['highContrast'] as bool? ?? false,
      reduceMotion: map['reduceMotion'] as bool? ?? false,
      isAdmin: map['isAdmin'] as bool? ?? false,
    );
  }
}
