import 'json_utils.dart';

class YoutubeVideo {
  const YoutubeVideo({
    required this.id,
    required this.treeId,
    required this.videoId,
    required this.titel,
    this.beschreibung,
    this.kanal = '',
    this.dauer,
    this.thumbnailUrl,
    this.url = '',
    this.sprache = 'de',
    this.schwierigkeit,
  });

  final int id;
  final int treeId;
  final String videoId;
  final String titel;
  final String? beschreibung;
  final String kanal;
  final String? dauer;
  final String? thumbnailUrl;
  final String url;
  final String sprache;
  final String? schwierigkeit;

  factory YoutubeVideo.fromJson(Map<String, dynamic> json) {
    return YoutubeVideo(
      id: readInt(json['id']),
      treeId: readInt(json['treeId']),
      videoId: readString(json['videoId']),
      titel: readString(json['titel']),
      beschreibung: readStringOrNull(json['beschreibung']),
      kanal: readString(json['kanal']),
      dauer: readStringOrNull(json['dauer']),
      thumbnailUrl: readStringOrNull(json['thumbnailUrl']),
      url: readString(json['url']),
      sprache: readString(json['sprache'], 'de'),
      schwierigkeit: readStringOrNull(json['schwierigkeit']),
    );
  }
}
