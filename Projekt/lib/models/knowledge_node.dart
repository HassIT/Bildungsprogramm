import 'community_note.dart';
import 'json_utils.dart';
import 'youtube_video.dart';

class TreePathItem {
  const TreePathItem({
    required this.id,
    required this.titel,
    this.detailgrad = 0,
    this.sprachen = const ['de'],
  });

  final int id;
  final String titel;
  final int detailgrad;
  final List<String> sprachen;

  factory TreePathItem.fromJson(Map<String, dynamic> json) {
    final parsed = readStringList(json['sprachen']);
    return TreePathItem(
      id: readInt(json['id']),
      titel: readString(json['titel']),
      detailgrad: readInt(json['detailgrad']),
      sprachen: parsed.isEmpty ? const ['de'] : parsed,
    );
  }
}

class KnowledgeNode {
  const KnowledgeNode({
    required this.id,
    required this.titel,
    this.parentId,
    this.detailgrad = 0,
    this.status = 'angelegt',
    this.sprache = 'de',
    this.sprachen = const ['de'],
    this.beschreibung,
    this.schwierigkeit,
    this.lernzeitMin,
    this.voraussetzungId,
    this.mimeId,
    this.childCount = 0,
    this.videoCount = 0,
    this.noteCount = 0,
    this.viewCount = 0,
    this.understood = false,
    this.mime,
    this.children = const [],
    this.videos = const [],
    this.notes = const [],
    this.ancestors = const [],
  });

  final int id;
  final String titel;
  final int? parentId;
  final int detailgrad;
  final String status;
  final String sprache;
  final List<String> sprachen;
  final String? beschreibung;
  final String? schwierigkeit;
  final int? lernzeitMin;
  final int? voraussetzungId;
  final String? mimeId;
  final int childCount;
  final int videoCount;
  final int noteCount;
  final int viewCount;
  final bool understood;
  final MimeReference? mime;
  final List<KnowledgeNode> children;
  final List<YoutubeVideo> videos;
  final List<CommunityNote> notes;
  final List<TreePathItem> ancestors;

  bool get isVerified => status == 'geprueft';
  bool get hasChildren => childCount > 0 || children.isNotEmpty;

  factory KnowledgeNode.fromJson(Map<String, dynamic> json) {
    final sprache = readString(json['sprache'], 'de');
    final parsedSprachen = readStringList(json['sprachen']);
    return KnowledgeNode(
      id: readInt(json['id']),
      titel: readString(json['titel']),
      parentId: readIntOrNull(json['parentId']),
      detailgrad: readInt(json['detailgrad']),
      status: readString(json['status'], 'angelegt'),
      sprache: sprache,
      sprachen: parsedSprachen.isEmpty ? [sprache] : parsedSprachen,
      beschreibung: readStringOrNull(json['beschreibung']),
      schwierigkeit: readStringOrNull(json['schwierigkeit']),
      lernzeitMin: readIntOrNull(json['lernzeitMin']),
      voraussetzungId: readIntOrNull(json['voraussetzungId']),
      mimeId: readStringOrNull(json['mimeId']),
      childCount: readInt(json['childCount']),
      videoCount: readInt(json['videoCount']),
      noteCount: readInt(json['noteCount']),
      viewCount: readInt(json['viewCount']),
      understood: json['understood'] == true,
      mime: json['mime'] is Map
          ? MimeReference.fromJson(asMap(json['mime']))
          : null,
      children: asMapList(json['children'])
          .map(KnowledgeNode.fromJson)
          .toList(growable: false),
      videos: asMapList(json['videos'])
          .map(YoutubeVideo.fromJson)
          .toList(growable: false),
      notes: asMapList(json['notes'])
          .map(CommunityNote.fromJson)
          .toList(growable: false),
      ancestors: asMapList(json['ancestors'])
          .map(TreePathItem.fromJson)
          .toList(growable: false),
    );
  }
}
