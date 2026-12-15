import 'json_utils.dart';

/// Kurs-Kategorie inklusive Prüfstatus.
class CourseCategory {
  const CourseCategory({
    required this.id,
    required this.name,
    this.status = 'in_pruefung',
    this.courseCount = 0,
  });

  final int id;
  final String name;
  final String status;
  final int courseCount;

  bool get isApproved => status == 'geprueft';
  bool get isPending => status == 'in_pruefung';

  factory CourseCategory.fromJson(Map<String, dynamic> json) {
    return CourseCategory(
      id: readInt(json['id']),
      name: readString(json['name']),
      status: readString(json['status'], 'in_pruefung'),
      courseCount: readInt(json['courseCount']),
    );
  }
}

/// Ergebnis der sofortigen Kategorie-Prüfung.
class CategoryCheck {
  const CategoryCheck({
    required this.name,
    required this.exists,
    this.status,
    this.category,
  });

  final String name;
  final bool exists;
  final String? status;
  final CourseCategory? category;

  factory CategoryCheck.fromJson(Map<String, dynamic> json) {
    final rawCategory = json['category'];
    return CategoryCheck(
      name: readString(json['name']),
      exists: readBool(json['exists']),
      status: readStringOrNull(json['status']),
      category: rawCategory is Map
          ? CourseCategory.fromJson(asMap(rawCategory))
          : null,
    );
  }
}
