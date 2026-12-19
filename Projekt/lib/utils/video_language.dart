/// Prüft, ob ein Video in der angegebenen App-Sprache verfügbar ist.
///
/// Akzeptiert Sprachcodes wie `de`, `de-DE`, `de_DE` sowie einige
/// ausgeschriebene Sprachnamen, die aus YouTube-Metadaten stammen können.
bool videoMatchesLanguage(String sprache, String languageCode) {
  final code = languageCode.trim().toLowerCase();
  if (code.isEmpty) return true;
  var value = sprache.trim().toLowerCase().replaceAll('_', '-');
  if (value.isEmpty) return false;
  const aliases = <String, String>{
    'deutsch': 'de',
    'german': 'de',
    'englisch': 'en',
    'english': 'en',
    'spanisch': 'es',
    'spanish': 'es',
    'español': 'es',
    'polnisch': 'pl',
    'polish': 'pl',
    'polski': 'pl',
    'französisch': 'fr',
    'french': 'fr',
    'français': 'fr',
  };
  value = aliases[value] ?? value;
  return value == code ||
      value.startsWith('$code-') ||
      value.startsWith('$code ');
}


/// Prüft, ob ein Inhalt zu mindestens einer der angegebenen Sprachen passt.
///
/// Ist die Liste leer, wird wie im Profil-Standard Deutsch verwendet.
bool contentMatchesAnyLanguage(String sprache, Iterable<String> languageCodes) {
  final codes = languageCodes
      .map((code) => code.trim().toLowerCase())
      .where((code) => code.isNotEmpty)
      .toList(growable: false);
  if (codes.isEmpty) return videoMatchesLanguage(sprache, 'de');
  return codes.any((code) => videoMatchesLanguage(sprache, code));
}


/// Prüft, ob ein Video direkt oder über eine Übersetzungssprache passt.
bool videoMatchesLanguageList(
  String sprache,
  Iterable<String> sprachen,
  String languageCode,
) {
  if (videoMatchesLanguage(sprache, languageCode)) return true;
  return sprachen.any((code) => videoMatchesLanguage(code, languageCode));
}

/// Prüft, ob ein Video zu mindestens einer der Profilsprachen passt
/// (inklusive der Sprachen, in die es übersetzt werden kann).
bool contentMatchesAnyLanguageList(
  String sprache,
  Iterable<String> sprachen,
  Iterable<String> languageCodes,
) {
  final codes = languageCodes
      .map((code) => code.trim().toLowerCase())
      .where((code) => code.isNotEmpty)
      .toList(growable: false);
  if (codes.isEmpty) {
    return videoMatchesLanguageList(sprache, sprachen, 'de');
  }
  return codes.any(
    (code) => videoMatchesLanguageList(sprache, sprachen, code),
  );
}
