import 'dart:convert';

import '../core/l10n/l10n.dart';

/// Die Sprache des Handys, falls keine eigene gewählt ist.
String deviceLanguage = 'de';

/// Was sich in den Einstellungen ändern lässt.
class AppSettings {
  const AppSettings({
    this.language = '',
    this.use24h = true,
    this.sound = true,
    this.vibrate = true,
    this.nagMinutes = 5,
    this.nagCount,
    this.skippedVersion = '',
  });

  factory AppSettings.fromJson(String? json) {
    if (json == null) return const AppSettings();
    final map = jsonDecode(json) as Map<String, dynamic>;
    return AppSettings(
      language: map['language'] as String? ?? '',
      use24h: map['use24h'] as bool? ?? true,
      sound: map['sound'] as bool? ?? true,
      vibrate: map['vibrate'] as bool? ?? true,
      nagMinutes: map['nagMinutes'] as int? ?? 5,
      nagCount: map['nagCount'] as int?,
      skippedVersion: map['skippedVersion'] as String? ?? '',
    );
  }

  /// 'de', 'en' oder leer für die Sprache des Handys.
  final String language;
  final bool use24h;
  final bool sound;
  final bool vibrate;

  /// Vorgabe für neue Ereignisse und Regeln.
  final int nagMinutes;

  /// `null` heißt: bis zur Bestätigung, 0 heißt: aus.
  final int? nagCount;

  /// Diese Version soll nicht mehr angeboten werden.
  final String skippedVersion;

  String toJson() => jsonEncode({
    'language': language,
    'use24h': use24h,
    'sound': sound,
    'vibrate': vibrate,
    'nagMinutes': nagMinutes,
    'nagCount': ?nagCount,
    'skippedVersion': skippedVersion,
  });

  AppSettings copyWith({
    String? language,
    bool? use24h,
    bool? sound,
    bool? vibrate,
    String? skippedVersion,
  }) => AppSettings(
    language: language ?? this.language,
    use24h: use24h ?? this.use24h,
    sound: sound ?? this.sound,
    vibrate: vibrate ?? this.vibrate,
    nagMinutes: nagMinutes,
    nagCount: nagCount,
    skippedVersion: skippedVersion ?? this.skippedVersion,
  );

  AppSettings withNag(int minutes, int? count) => AppSettings(
    language: language,
    use24h: use24h,
    sound: sound,
    vibrate: vibrate,
    nagMinutes: minutes,
    nagCount: count,
    skippedVersion: skippedVersion,
  );

  /// Stellt Sprache und Uhrzeit für die ganze App ein.
  void apply() {
    appLanguage = language.isEmpty ? deviceLanguage : language;
    appUse24h = use24h;
  }
}
