import 'package:intl/intl.dart';

/// Einheitliche Formatierung für Datum, Zeit und Zahlen.
class Fmt {
  const Fmt._();

  static final DateFormat _date = DateFormat('dd.MM.yyyy', 'de_DE');
  static final DateFormat _time = DateFormat('HH:mm', 'de_DE');
  static final DateFormat _dateTime = DateFormat('EEE, dd.MM.yyyy · HH:mm', 'de_DE');
  static final NumberFormat _number = NumberFormat.decimalPattern('de_DE');

  static String date(DateTime? value) => value == null ? '–' : _date.format(value);

  static String time(DateTime? value) => value == null ? '–' : _time.format(value);

  static String dateTime(DateTime? value) =>
      value == null ? '–' : _dateTime.format(value);

  static String number(num? value) =>
      value == null ? '–' : _number.format(value);

  static String duration(int? minutes) {
    if (minutes == null || minutes <= 0) return '–';
    if (minutes < 60) return '$minutes Min.';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    return rest == 0 ? '$hours Std.' : '$hours Std. $rest Min.';
  }

  static String rating(double? value) =>
      value == null ? '–' : value.toStringAsFixed(1).replaceAll('.', ',');

  static String age(DateTime? birthday, {DateTime? today}) {
    if (birthday == null) return '–';
    final now = today ?? DateTime.now();
    var years = now.year - birthday.year;
    final hadBirthday = now.month > birthday.month ||
        (now.month == birthday.month && now.day >= birthday.day);
    if (!hadBirthday) years -= 1;
    return years < 0 ? '–' : '$years J.';
  }

  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  static String statusLabel(String status) {
    switch (status) {
      case 'aktiv':
        return 'Aktiv';
      case 'pausiert':
        return 'Pausiert';
      case 'beendet':
        return 'Beendet';
      case 'entwurf':
        return 'Entwurf';
      case 'geplant':
        return 'Geplant';
      case 'geschlossen':
        return 'Geschlossen';
      case 'angemeldet':
        return 'Angemeldet';
      case 'bestaetigt':
        return 'Bestätigt';
      case 'teilgenommen':
        return 'Teilgenommen';
      case 'abgemeldet':
        return 'Abgemeldet';
      case 'warteliste':
        return 'Warteliste';
      case 'abgesagt':
        return 'Abgesagt';
      case 'abgeschlossen':
        return 'Abgeschlossen';
      case 'angelegt':
        return 'Angelegt';
      case 'in_pruefung':
        return 'In Prüfung';
      case 'geprueft':
        return 'Geprüft';
      case 'basis':
        return 'Basis';
      case 'fortgeschritten':
        return 'Fortgeschritten';
      case 'experte':
        return 'Experte';
      case 'korrektur':
        return 'Korrektur';
      case 'ergaenzung':
        return 'Ergänzung';
      case 'pruefhinweis':
        return 'Prüfhinweis';
      case 'praxistipp':
        return 'Praxistipp';
      default:
        return capitalize(status);
    }
  }
}
