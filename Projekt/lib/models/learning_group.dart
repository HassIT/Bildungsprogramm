import 'json_utils.dart';

/// Lerngruppe mit Eigentümer und Mitgliederzahl.
class LearningGroup {
  const LearningGroup({
    required this.id,
    required this.name,
    this.description,
    this.ownerUserId = 0,
    this.memberCount = 0,
    this.isOwner = false,
    this.members = const [],
    this.createdAt,
  });

  final String id;
  final String name;
  final String? description;
  final int ownerUserId;
  final int memberCount;
  final bool isOwner;
  final List<LearningGroupMember> members;
  final DateTime? createdAt;

  factory LearningGroup.fromJson(Map<String, dynamic> json) {
    return LearningGroup(
      id: readString(json['id']),
      name: readString(json['name']),
      description: readStringOrNull(json['description']),
      ownerUserId: readInt(json['ownerUserId']),
      memberCount: readInt(json['memberCount']),
      isOwner: json['isOwner'] == true,
      members: asMapList(json['members'])
          .map(LearningGroupMember.fromJson)
          .toList(growable: false),
      createdAt: readDate(json['createdAt']),
    );
  }
}

class LearningGroupMember {
  const LearningGroupMember({
    required this.groupId,
    required this.userId,
    required this.role,
    this.firstName,
    this.lastName,
    this.email,
    this.barcodeCode,
  });

  final String groupId;
  final int userId;
  final String role;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? barcodeCode;

  bool get isOwner => role == 'owner';

  String get displayName {
    final name = [firstName, lastName]
        .where((part) => part != null && part.trim().isNotEmpty)
        .join(' ')
        .trim();
    if (name.isNotEmpty) return name;
    return email ?? 'Benutzer $userId';
  }

  factory LearningGroupMember.fromJson(Map<String, dynamic> json) {
    return LearningGroupMember(
      groupId: readString(json['groupId']),
      userId: readInt(json['userId']),
      role: readString(json['role'], 'member'),
      firstName: readStringOrNull(json['firstName']),
      lastName: readStringOrNull(json['lastName']),
      email: readStringOrNull(json['email']),
      barcodeCode: readStringOrNull(json['barcodeCode']),
    );
  }
}
