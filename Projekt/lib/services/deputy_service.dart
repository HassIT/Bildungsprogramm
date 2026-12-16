import 'package:dio/dio.dart';

import '../models/models.dart';
import 'api_client.dart';

/// Barcode und Stellvertreter-Regelung rund um das eigene Profil.
class DeputyService {
  DeputyService(this._client);

  final ApiClient _client;

  /// Öffentliche URL des QR-Code-Bildes zu einem Barcode-Code.
  String barcodeQrUrl(String code) =>
      '${_client.baseUrl}/api/barcode/${Uri.encodeComponent(code)}';

  /// Lädt Barcode, Stellvertreter und stornierbare Buchungen.
  Future<DeputyOverview> fetchOverview() async {
    final json = await _client.getObject('/api/deputies');
    return DeputyOverview.fromJson(json);
  }

  /// Aktiviert/deaktiviert die Stellvertreter-Regelung.
  Future<void> setEnabled(bool enabled) async {
    await _client.patch('/api/deputies/settings', body: {'enabled': enabled});
  }

  /// Fügt einen Stellvertreter anhand eines Fotos seines Barcodes hinzu.
  Future<Deputy> addByBarcodePhoto(PickedFile image, {String? eventId}) async {
    final json = await _client.postMultipart(
      '/api/deputies/scan',
      fields: {
        if (eventId != null && eventId.isNotEmpty) 'eventId': eventId,
      },
      files: {
        'image': [
          MultipartFile.fromBytes(
            image.bytes,
            filename: image.name,
            contentType: DioMediaType.parse(image.mimeType),
          ),
        ],
      },
    );
    return Deputy.fromJson(json);
  }

  /// Fügt einen Stellvertreter anhand des Klartext-Codes hinzu.
  Future<Deputy> addByCode(String code, {String? eventId}) async {
    final json = await _client.post(
      '/api/deputies/code',
      body: {
        'code': code.trim(),
        if (eventId != null && eventId.isNotEmpty) 'eventId': eventId,
      },
    );
    return Deputy.fromJson(json);
  }

  /// Entfernt einen Stellvertreter.
  Future<void> remove(String deputyId) =>
      _client.delete('/api/deputies/$deputyId');

  /// Storniert eine Termin-Anmeldung eines Vertretenen.
  Future<void> cancelRepresentedEvent(String userId, String eventId) =>
      _client.delete('/api/deputies/represented/$userId/events/$eventId');

  /// Storniert eine Kurs-Buchung eines Vertretenen.
  Future<void> cancelRepresentedCourse(String userId, String courseId) =>
      _client.delete('/api/deputies/represented/$userId/courses/$courseId');
}
