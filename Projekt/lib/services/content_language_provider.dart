import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'locale_provider.dart';

/// Verwaltet die Sprache, in der Videos und Inhalte gefiltert werden.
///
/// Diese Auswahl ist bewusst unabhängig von der UI-Sprache ([LocaleProvider]).
class ContentLanguageProvider extends ChangeNotifier {
  ContentLanguageProvider() {
    _load();
  }

  static const String _keyContentLanguage = 'content_language';
  static const List<String> supportedCodes = ['de', 'en', 'es', 'pl', 'fr'];
  static const String defaultCode = 'de';

  String _languageCode = defaultCode;

  String get languageCode => _languageCode;
  String get languageName =>
      LocaleProvider.languageNames[_languageCode] ?? _languageCode;
  bool get loaded => _loaded;
  bool _loaded = false;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_keyContentLanguage);
      if (code != null && supportedCodes.contains(code)) {
        _languageCode = code;
      }
    } catch (_) {
      // Ohne SharedPreferences bleibt Deutsch die Standardsprache.
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLanguageCode(String code) async {
    if (!supportedCodes.contains(code) || code == _languageCode) return;
    _languageCode = code;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyContentLanguage, _languageCode);
    } catch (_) {
      // Auswahl bleibt für die laufende Sitzung erhalten.
    }
  }
}
