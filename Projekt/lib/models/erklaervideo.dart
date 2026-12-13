import 'dart:typed_data';

import 'json_utils.dart';

/// Eine vom Benutzer ausgewählte Datei (Referenzbild oder -video).
class PickedFile {
  const PickedFile({
    required this.name,
    required this.bytes,
    required this.mimeType,
    this.previewUrl,
  });

  final String name;
  final Uint8List bytes;
  final String mimeType;

  /// Objekt-URL für die Vorschau (auf Web gesetzt, sonst null).
  final String? previewUrl;

  int get size => bytes.length;

  String get formattedSize {
    if (size >= 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (size >= 1024) return '${(size / 1024).toStringAsFixed(0)} KB';
    return '$size B';
  }
}

/// Ein fertig gerendertes Erklär-Video.
class Erklaervideo {
  const Erklaervideo({
    required this.id,
    this.schedulerId,
    required this.titel,
    this.prompt,
    this.sprachtext,
    required this.dateiname,
    this.thumbnail,
    this.mimeType = 'video/mp4',
    this.dauerSekunden,
    this.groesseBytes,
    this.breite,
    this.hoehe,
    this.createdAt,
  });

  final int id;
  final int? schedulerId;
  final String titel;
  final String? prompt;
  final String? sprachtext;
  final String dateiname;
  final String? thumbnail;
  final String mimeType;
  final double? dauerSekunden;
  final int? groesseBytes;
  final int? breite;
  final int? hoehe;
  final DateTime? createdAt;

  factory Erklaervideo.fromJson(Map<String, dynamic> json) {
    return Erklaervideo(
      id: readInt(json['id']),
      schedulerId: readIntOrNull(json['schedulerId']),
      titel: readString(json['titel'], 'Erklärvideo'),
      prompt: readStringOrNull(json['prompt']),
      sprachtext: readStringOrNull(json['sprachtext']),
      dateiname: readString(json['dateiname']),
      thumbnail: readStringOrNull(json['thumbnail']),
      mimeType: readString(json['mimeType'], 'video/mp4'),
      dauerSekunden: readDoubleOrNull(json['dauerSekunden']),
      groesseBytes: readIntOrNull(json['groesseBytes']),
      breite: readIntOrNull(json['breite']),
      hoehe: readIntOrNull(json['hoehe']),
      createdAt: readDate(json['createdAt']),
    );
  }
}

/// Ein Eintrag aus der Scheduler-Tabelle (asynchroner Auftrag).
class SchedulerTask {
  const SchedulerTask({
    required this.id,
    required this.status,
    required this.fortschritt,
    this.nachricht,
    this.titel,
    this.prompt,
    this.dauerSekunden,
    this.fehler,
    this.ergebnis,
    this.createdAt,
    this.finishedAt,
  });

  final int id;
  final String status;
  final int fortschritt;
  final String? nachricht;
  final String? titel;
  final String? prompt;
  final int? dauerSekunden;
  final String? fehler;
  final Erklaervideo? ergebnis;
  final DateTime? createdAt;
  final DateTime? finishedAt;

  bool get isActive => status == 'queued' || status == 'running';
  bool get isDone => status == 'done';
  bool get isFailed => status == 'failed' || status == 'cancelled';

  factory SchedulerTask.fromJson(Map<String, dynamic> json) {
    return SchedulerTask(
      id: readInt(json['id']),
      status: readString(json['status'], 'queued'),
      fortschritt: readInt(json['fortschritt']),
      nachricht: readStringOrNull(json['nachricht']),
      titel: readStringOrNull(json['titel']),
      prompt: readStringOrNull(json['prompt']),
      dauerSekunden: readIntOrNull(json['dauerSekunden']),
      fehler: readStringOrNull(json['fehler']),
      ergebnis: json['ergebnis'] is Map
          ? Erklaervideo.fromJson(asMap(json['ergebnis']))
          : null,
      createdAt: readDate(json['createdAt']),
      finishedAt: readDate(json['finishedAt']),
    );
  }
}
