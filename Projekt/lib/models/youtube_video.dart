import 'json_utils.dart';

class YoutubeVideo {
  const YoutubeVideo({
    required this.id,
    required this.treeId,
    required this.videoId,
    required this.titel,
    this.beschreibung,
    this.transkript,
    this.kanal = '',
    this.dauer,
    this.thumbnailUrl,
    this.url = '',
    this.sprache = 'de',
    this.sprachen = const ['de'],
    this.schwierigkeit,
    this.aufrufe,
    this.veroeffentlicht,
    this.treeTitel,
  });

  final int id;
  final int treeId;
  final String videoId;
  final String titel;
  final String? beschreibung;
  final String? transkript;
  final String kanal;
  final String? dauer;
  final String? thumbnailUrl;
  final String url;
  final String sprache;
  final List<String> sprachen;
  final String? schwierigkeit;
  final int? aufrufe;
  final DateTime? veroeffentlicht;
  final String? treeTitel;

  factory YoutubeVideo.fromJson(Map<String, dynamic> json) {
    final sprache = readString(json['sprache'], 'de');
    final parsedSprachen = readStringList(json['sprachen']);
    return YoutubeVideo(
      id: readInt(json['id']),
      treeId: readInt(json['treeId']),
      videoId: readString(json['videoId']),
      titel: readString(json['titel']),
      beschreibung: readStringOrNull(json['beschreibung']),
      transkript: readStringOrNull(json['transkript']),
      kanal: readString(json['kanal']),
      dauer: readStringOrNull(json['dauer']),
      thumbnailUrl: readStringOrNull(json['thumbnailUrl']),
      url: readString(json['url']),
      sprache: sprache,
      sprachen: parsedSprachen.isEmpty ? [sprache] : parsedSprachen,
      schwierigkeit: readStringOrNull(json['schwierigkeit']),
      aufrufe: readIntOrNull(json['aufrufe']),
      veroeffentlicht: readDate(json['veroeffentlicht']),
      treeTitel: readStringOrNull(json['treeTitel']),
    );
  }
}
