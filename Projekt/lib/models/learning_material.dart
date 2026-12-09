import 'json_utils.dart';

class LearningMaterial {
  const LearningMaterial({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.courseName,
    this.materialType = 'dokument',
    this.hasContent = false,
    this.fileSizeBytes,
    this.downloadCount = 0,
  });

  final String id;
  final String title;
  final String? description;
  final String? content;
  final String? courseName;
  final String materialType;
  final bool hasContent;
  final int? fileSizeBytes;
  final int downloadCount;

  factory LearningMaterial.fromJson(Map<String, dynamic> json) {
    return LearningMaterial(
      id: readString(json['id']),
      title: readString(json['title']),
      description: readStringOrNull(json['description']),
      content: readStringOrNull(json['content']),
      courseName: readStringOrNull(json['courseName']),
      materialType: readString(json['materialType'], 'dokument'),
      hasContent: readBool(json['hasContent']) ||
          (json['content'] != null && readString(json['content']).isNotEmpty),
      fileSizeBytes: readIntOrNull(json['fileSizeBytes']),
      downloadCount: readInt(json['downloadCount']),
    );
  }
}
