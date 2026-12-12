import '../models/erklaervideo.dart';

/// Platzhalter für Plattformen ohne Dateiauswahl (z. B. Android/iOS).
Future<List<PickedFile>> pickImages() async => const [];

Future<PickedFile?> pickVideo() async => null;
