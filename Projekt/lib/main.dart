import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE');
  await initializeDateFormatting('en_US');
  await initializeDateFormatting('es_ES');
  await initializeDateFormatting('pl_PL');
  await initializeDateFormatting('fr_FR');
  runApp(const BildungsprogrammApp());
}
