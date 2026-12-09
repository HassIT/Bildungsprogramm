import 'json_utils.dart';

class LearningMaterial {
  const LearningMaterial({
    required this.id,
    required this.title,
    this.description,
    this.contentUrl,
    this.filePath,
    this.materialType = 'dokument',
    this.fileSizeBytes,
    this.downloadCount = 0,
  });

  final String id;
  final String title;
  final String? description;
  final String? contentUrl;
  final String? filePath;
  final String materialType;
  final int? fileSizeBytes;
  final int downloadCount;

  factory LearningMaterial.fromJson(Map<String, dynamic> json) {
    return LearningMaterial(
      id: readString(json['id']),
      title: readString(json['title']),
      description: readStringOrNull(json['description']),
      contentUrl: readStringOrNull(json['contentUrl']),
      filePath: readStringOrNull(json['filePath']),
      materialType: readString(json['materialType'], 'dokument'),
      fileSizeBytes: readIntOrNull(json['fileSizeBytes']),
      downloadCount: readInt(json['downloadCount']),
    );
  }
}
