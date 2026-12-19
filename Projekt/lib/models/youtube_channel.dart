import 'json_utils.dart';

/// Modell für einen importierten YouTube-Kanal.
class YouTubeChannel {
  const YouTubeChannel({
    required this.id,
    this.kanalId,
    required this.kanalName,
    required this.kanalUrl,
    this.kanalBanner,
    this.kanalBeschreibung,
    this.sprache = 'de',
    this.createdBy,
    this.canEdit = false,
    this.canDelete = false,
    this.status = 'pending',
    this.fortschritt = 0,
    this.nachricht,
    this.fehler,
    this.videoCount = 0,
    this.createdAt,
    this.finishedAt,
  });

  final int id;
  final String? kanalId;
  final String kanalName;
  final String kanalUrl;
  final String? kanalBanner;
  final String? kanalBeschreibung;
  final String sprache;
  final int? createdBy;
  final bool canEdit;
  final bool canDelete;
  final String status;
  final int fortschritt;
  final String? nachricht;
  final String? fehler;
  final int videoCount;
  final DateTime? createdAt;
  final DateTime? finishedAt;

  bool get isImporting => status == 'importing';
  bool get isAnalyzing => status == 'analysing';
  bool get isDone => status == 'done';
  bool get isFailed => status == 'failed';

  factory YouTubeChannel.fromJson(Map<String, dynamic> json) {
    return YouTubeChannel(
      id: readInt(json['id']),
      kanalId: readStringOrNull(json['kanalId']),
      kanalName: readString(json['kanalName']),
      kanalUrl: readString(json['kanalUrl']),
      kanalBanner: readStringOrNull(json['kanalBanner']),
      kanalBeschreibung: readStringOrNull(json['kanalBeschreibung']),
      sprache: readString(json['sprache'], 'de'),
      createdBy: readIntOrNull(json['createdBy']),
      canEdit: json['canEdit'] == true,
      canDelete: json['canDelete'] == true,
      status: readString(json['status'], 'pending'),
      fortschritt: readInt(json['fortschritt']),
      nachricht: readStringOrNull(json['nachricht']),
      fehler: readStringOrNull(json['fehler']),
      videoCount: readInt(json['videoCount']),
      createdAt: readDate(json['createdAt']),
      finishedAt: readDate(json['finishedAt']),
    );
  }
}

/// Status-Info eines Kanal-Imports.
class ChannelImportStatus {
  const ChannelImportStatus({
    required this.id,
    required this.status,
    required this.fortschritt,
    this.nachricht,
    this.fehler,
    this.videoCount = 0,
    this.finishedAt,
  });

  final int id;
  final String status;
  final int fortschritt;
  final String? nachricht;
  final String? fehler;
  final int videoCount;
  final DateTime? finishedAt;

  bool get isDone => status == 'done';
  bool get isFailed => status == 'failed';
  bool get isInProgress => !isDone && !isFailed;

  factory ChannelImportStatus.fromJson(Map<String, dynamic> json) {
    return ChannelImportStatus(
      id: readInt(json['id']),
      status: readString(json['status']),
      fortschritt: readInt(json['fortschritt']),
      nachricht: readStringOrNull(json['nachricht']),
      fehler: readStringOrNull(json['fehler']),
      videoCount: readInt(json['videoCount']),
      finishedAt: readDate(json['finishedAt']),
    );
  }
}

/// Ein Video eines importierten YouTube-Kanals inkl. Analyse-Ergebnis.
class YouTubeChannelVideo {
  const YouTubeChannelVideo({
    required this.id,
    required this.videoId,
    required this.titel,
    this.beschreibung,
    this.kanal,
    this.dauer,
    this.thumbnailUrl,
    required this.url,
    this.aufrufe,
    this.veroeffentlicht,
    this.sprache = 'de',
    this.sprachen = const ['de'],
    this.analyseStatus = 'pending',
    this.assignedTreeId,
    this.assignedTreeTitel,
    this.vorgeschlagenerTreeId,
    this.vorgeschlagenerTreeTitel,
    this.zugeordnetesFach,
    this.konfidenz,
    this.analyseNotiz,
  });

  final int id;
  final String videoId;
  final String titel;
  final String? beschreibung;
  final String? kanal;
  final String? dauer;
  final String? thumbnailUrl;
  final String url;
  final int? aufrufe;
  final DateTime? veroeffentlicht;
  final String sprache;
  final List<String> sprachen;
  final String analyseStatus;
  final int? assignedTreeId;
  final String? assignedTreeTitel;
  final int? vorgeschlagenerTreeId;
  final String? vorgeschlagenerTreeTitel;
  final String? zugeordnetesFach;
  final double? konfidenz;
  final String? analyseNotiz;

  bool get isAssigned => analyseStatus == 'assigned';
  bool get isReview => analyseStatus == 'review';
  bool get isPending =>
      analyseStatus == 'pending' || analyseStatus == 'analyzing';

  int? get konfidenzProzent =>
      konfidenz == null ? null : (konfidenz! * 100).round();

  factory YouTubeChannelVideo.fromJson(Map<String, dynamic> json) {
    final sprache = readString(json['sprache'], 'de');
    final parsedSprachen = readStringList(json['sprachen']);
    return YouTubeChannelVideo(
      id: readInt(json['id']),
      videoId: readString(json['videoId']),
      titel: readString(json['titel'], 'Unbekanntes Video'),
      beschreibung: readStringOrNull(json['beschreibung']),
      kanal: readStringOrNull(json['kanal']),
      dauer: readStringOrNull(json['dauer']),
      thumbnailUrl: readStringOrNull(json['thumbnailUrl']),
      url: readString(json['url']),
      aufrufe: readIntOrNull(json['aufrufe']),
      veroeffentlicht: readDate(json['veroeffentlicht']),
      sprache: sprache,
      sprachen: parsedSprachen.isEmpty ? [sprache] : parsedSprachen,
      analyseStatus: readString(json['analyseStatus'], 'pending'),
      assignedTreeId: readIntOrNull(json['assignedTreeId']),
      assignedTreeTitel: readStringOrNull(json['assignedTreeTitel']),
      vorgeschlagenerTreeId: readIntOrNull(json['vorgeschlagenerTreeId']),
      vorgeschlagenerTreeTitel: readStringOrNull(json['vorgeschlagenerTreeTitel']),
      zugeordnetesFach: readStringOrNull(json['zugeordnetesFach']),
      konfidenz: readDoubleOrNull(json['konfidenz']),
      analyseNotiz: readStringOrNull(json['analyseNotiz']),
    );
  }
}

/// Detail-Modell mit Kanal und seinen Videos.
class YouTubeChannelDetailModel {
  const YouTubeChannelDetailModel({
    required this.channel,
    required this.videos,
  });

  final YouTubeChannel channel;
  final List<YouTubeChannelVideo> videos;

  factory YouTubeChannelDetailModel.fromJson(Map<String, dynamic> json) {
    return YouTubeChannelDetailModel(
      channel: YouTubeChannel.fromJson(json['channel'] as Map<String, dynamic>),
      videos: asMapList(json['videos'])
          .map(YouTubeChannelVideo.fromJson)
          .toList(growable: false),
    );
  }
}
