import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Verwaltet die aktive App-Sprache und speichert sie in SharedPreferences.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider() {
    _load();
  }

  static const String _keyLocale = 'app_locale';
  static const Locale german = Locale('de');
  static const Locale english = Locale('en');
  static const Locale spanish = Locale('es');
  static const Locale polish = Locale('pl');
  static const Locale french = Locale('fr');

  static const List<Locale> supportedLocales = [
    german,
    english,
    spanish,
    polish,
    french,
  ];

  static const Map<String, String> languageNames = {
    'de': 'Deutsch',
    'en': 'English',
    'es': 'Español',
    'pl': 'Polski',
    'fr': 'Français',
  };

  static const Map<String, String> languageFlags = {
    'de': '🇩🇪',
    'en': '🇬🇧',
    'es': '🇪🇸',
    'pl': '🇵🇱',
    'fr': '🇫🇷',
  };

  static const Map<String, String> _intlLocales = {
    'de': 'de_DE',
    'en': 'en_US',
    'es': 'es_ES',
    'pl': 'pl_PL',
    'fr': 'fr_FR',
  };

  Locale _locale = german;
  bool _loaded = false;

  Locale get locale => _locale;
  bool get loaded => _loaded;

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_keyLocale);
      if (code != null && supportedLocales.any((l) => l.languageCode == code)) {
        _locale = Locale(code);
      }
    } catch (_) {
      // Ohne SharedPreferences bleibt Deutsch die Standardsprache.
    }
    _applyIntlLocale();
    _loaded = true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode == _locale.languageCode) return;
    _locale = supportedLocales.firstWhere(
      (l) => l.languageCode == locale.languageCode,
      orElse: () => german,
    );
    _applyIntlLocale();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLocale, _locale.languageCode);
    } catch (_) {
      // Sprache bleibt für die laufende Sitzung umgestellt.
    }
  }

  void _applyIntlLocale() {
    Intl.defaultLocale =
        _intlLocales[_locale.languageCode] ?? 'de_DE';
  }

  static void applyLocale(Locale locale) {
    Intl.defaultLocale = _intlLocales[locale.languageCode] ?? 'de_DE';
  }
}
