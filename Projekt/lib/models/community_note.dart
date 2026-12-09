import 'json_utils.dart';

class CommunityNote {
  const CommunityNote({
    required this.noteId,
    required this.treeId,
    required this.autor,
    required this.notizText,
    this.erstelltAm,
    this.kategorie = 'praxistipp',
    this.verifiziert = false,
  });

  final String noteId;
  final int treeId;
  final String autor;
  final String notizText;
  final DateTime? erstelltAm;
  final String kategorie;
  final bool verifiziert;

  factory CommunityNote.fromJson(Map<String, dynamic> json) {
    return CommunityNote(
      noteId: readString(json['noteId']),
      treeId: readInt(json['treeId']),
      autor: readString(json['autor']),
      notizText: readString(json['notizText']),
      erstelltAm: readDate(json['erstelltAm']),
      kategorie: readString(json['kategorie'], 'praxistipp'),
      verifiziert: readBool(json['verifiziert']),
    );
  }
}

class MimeReference {
  const MimeReference({
    required this.id,
    required this.mimeType,
    required this.dateiendung,
    required this.medienkategorie,
    this.beschreibung,
  });

  final String id;
  final String mimeType;
  final String dateiendung;
  final String medienkategorie;
  final String? beschreibung;

  factory MimeReference.fromJson(Map<String, dynamic> json) {
    return MimeReference(
      id: readString(json['id']),
      mimeType: readString(json['mimeType']),
      dateiendung: readString(json['dateiendung']),
      medienkategorie: readString(json['medienkategorie']),
      beschreibung: readStringOrNull(json['beschreibung']),
    );
  }
}
