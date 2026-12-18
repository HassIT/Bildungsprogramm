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
