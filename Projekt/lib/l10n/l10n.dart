import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'generated/app_localizations.dart';
import 'generated/app_localizations_de.dart';
import 'generated/app_localizations_en.dart';
import 'generated/app_localizations_es.dart';
import 'generated/app_localizations_pl.dart';
import 'generated/app_localizations_fr.dart';

export 'generated/app_localizations.dart';

/// Lokalisierung ohne BuildContext (Sprache kommt aus [Intl.defaultLocale]).
AppLocalizations get l10n => _currentL10n;

AppLocalizations get _currentL10n {
  final locale = (Intl.defaultLocale ?? 'de').toLowerCase();
  if (locale.startsWith('en')) return AppLocalizationsEn();
  if (locale.startsWith('es')) return AppLocalizationsEs();
  if (locale.startsWith('pl')) return AppLocalizationsPl();
  if (locale.startsWith('fr')) return AppLocalizationsFr();
  return AppLocalizationsDe();
}

/// Liefert die lokalisierte App-Sprache. Fällt auf Deutsch zurück, wenn die
/// App (z. B. in isolierten Widget-Tests) ohne Lokalisierungs-Delegates läuft.
extension L10nContext on BuildContext {
  AppLocalizations get l10n {
    try {
      return AppLocalizations.of(this);
    } catch (_) {
      // Ohne AppLocalizations-Delegate (z. B. in Widget-Tests) auf Deutsch
      // zurückfallen.
      return AppLocalizationsDe();
    }
  }
}
