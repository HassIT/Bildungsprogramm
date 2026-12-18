import 'package:intl/intl.dart';

import '../l10n/generated/app_localizations.dart';
import '../l10n/generated/app_localizations_de.dart';
import '../l10n/generated/app_localizations_en.dart';
import '../l10n/generated/app_localizations_es.dart';
import '../l10n/generated/app_localizations_pl.dart';
import '../l10n/generated/app_localizations_fr.dart';

/// Einheitliche Formatierung für Datum, Zeit und Zahlen. Die Sprache folgt
/// [Intl.defaultLocale], das beim Umschalten der App-Sprache gesetzt wird.
class Fmt {
  const Fmt._();

  static String get _locale =>
      (Intl.defaultLocale ?? 'de_DE').toLowerCase();

  static bool get _isEnglish => _locale.startsWith('en');
  static bool get _isGerman => _locale.startsWith('de');

  static String get _intlLocale {
    if (_locale.startsWith('en')) return 'en_US';
    if (_locale.startsWith('es')) return 'es_ES';
    if (_locale.startsWith('pl')) return 'pl_PL';
    if (_locale.startsWith('fr')) return 'fr_FR';
    return 'de_DE';
  }

  static AppLocalizations get _l10n {
    if (_locale.startsWith('en')) return AppLocalizationsEn();
    if (_locale.startsWith('es')) return AppLocalizationsEs();
    if (_locale.startsWith('pl')) return AppLocalizationsPl();
    if (_locale.startsWith('fr')) return AppLocalizationsFr();
    return AppLocalizationsDe();
  }

  static String get _datePattern {
    if (_locale.startsWith('en')) return 'MM/dd/yyyy';
    if (_locale.startsWith('es') || _locale.startsWith('fr')) {
      return 'dd/MM/yyyy';
    }
    return 'dd.MM.yyyy';
  }

  static DateFormat get _date => DateFormat(_datePattern, _intlLocale);

  static DateFormat get _time =>
      DateFormat('HH:mm', _intlLocale);

  static DateFormat get _dateTime => DateFormat(
        _isEnglish
            ? 'EEE, MMM d, yyyy · h:mm a'
            : (_locale.startsWith('es') || _locale.startsWith('fr'))
                ? 'EEE dd/MM/yyyy · HH:mm'
                : 'EEE, dd.MM.yyyy · HH:mm',
        _intlLocale,
      );

  static NumberFormat get _number =>
      NumberFormat.decimalPattern(_intlLocale);

  static String date(DateTime? value) => value == null ? '–' : _date.format(value);

  static String monthShort(DateTime? value) => value == null
      ? ''
      : DateFormat('MMM', _intlLocale).format(value);

  static String time(DateTime? value) => value == null ? '–' : _time.format(value);

  static String dateTime(DateTime? value) =>
      value == null ? '–' : _dateTime.format(value);

  static String number(num? value) =>
      value == null ? '–' : _number.format(value);

  static String duration(int? minutes) {
    if (minutes == null || minutes <= 0) return '–';
    if (_isGerman) {
      if (minutes < 60) return '$minutes Min.';
      final hours = minutes ~/ 60;
      final rest = minutes % 60;
      return rest == 0 ? '$hours Std.' : '$hours Std. $rest Min.';
    }
    if (_locale.startsWith('es')) {
      if (minutes < 60) return '$minutes min';
      final hours = minutes ~/ 60;
      final rest = minutes % 60;
      return rest == 0 ? '$hours h' : '$hours h $rest min';
    }
    if (_locale.startsWith('fr')) {
      if (minutes < 60) return '$minutes min';
      final hours = minutes ~/ 60;
      final rest = minutes % 60;
      return rest == 0 ? '$hours h' : '$hours h $rest min';
    }
    if (_locale.startsWith('pl')) {
      if (minutes < 60) return '$minutes min';
      final hours = minutes ~/ 60;
      final rest = minutes % 60;
      return rest == 0 ? '$hours godz.' : '$hours godz. $rest min';
    }
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours h' : '$hours h $rest min';
  }

  static String rating(double? value) {
    if (value == null) return '–';
    final fixed = value.toStringAsFixed(1);
    return _isEnglish ? fixed : fixed.replaceAll('.', ',');
  }

  static String age(DateTime? birthday, {DateTime? today}) {
    if (birthday == null) return '–';
    final now = today ?? DateTime.now();
    var years = now.year - birthday.year;
    final hadBirthday = now.month > birthday.month ||
        (now.month == birthday.month && now.day >= birthday.day);
    if (!hadBirthday) years -= 1;
    if (years < 0) return '–';
    if (_locale.startsWith('en')) return '$years yrs';
    if (_locale.startsWith('es')) return '$years a';
    if (_locale.startsWith('pl')) return '$years l.';
    if (_locale.startsWith('fr')) return '$years ans';
    return '$years J.';
  }

  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  static String statusLabel(String status) {
    final l = _l10n;
    switch (status) {
      case 'aktiv':
        return l.statusActive;
      case 'pausiert':
        return l.statusPaused;
      case 'beendet':
        return l.statusEnded;
      case 'entwurf':
        return l.statusDraft;
      case 'geplant':
        return l.statusPlanned;
      case 'geschlossen':
        return l.statusClosed;
      case 'angemeldet':
        return l.statusRegistered;
      case 'bestaetigt':
        return l.statusConfirmed;
      case 'teilgenommen':
        return l.statusParticipated;
      case 'abgemeldet':
        return l.statusCancelledRegistration;
      case 'warteliste':
        return l.statusWaitlist;
      case 'abgesagt':
        return l.statusCancelled;
      case 'abgeschlossen':
        return l.statusCompleted;
      case 'angelegt':
        return l.statusCreated;
      case 'in_pruefung':
        return l.statusInReview;
      case 'geprueft':
        return l.statusReviewed;
      case 'basis':
        return l.statusBasic;
      case 'fortgeschritten':
        return l.statusAdvanced;
      case 'experte':
        return l.statusExpert;
      case 'korrektur':
        return l.statusCorrection;
      case 'ergaenzung':
        return l.statusAddition;
      case 'pruefhinweis':
        return l.statusReviewNote;
      case 'praxistipp':
        return l.statusPracticalTip;
      default:
        return capitalize(status);
    }
  }
}
