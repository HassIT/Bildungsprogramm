import 'json_utils.dart';

class PersonRegistration {
  const PersonRegistration({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    this.status = 'angemeldet',
    this.startTime,
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final String status;
  final DateTime? startTime;

  factory PersonRegistration.fromJson(Map<String, dynamic> json) {
    return PersonRegistration(
      id: readString(json['id']),
      eventId: readString(json['eventId']),
      eventTitle: readString(json['eventTitle']),
      status: readString(json['status'], 'angemeldet'),
      startTime: readDate(json['startTime']),
    );
  }
}

class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.relationshipType,
    this.dateOfBirth,
    this.email,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? relationshipType;
  final DateTime? dateOfBirth;
  final String? email;

  String get displayName => '$firstName $lastName'.trim();

  factory FamilyMember.fromJson(Map<String, dynamic> json) {
    return FamilyMember(
      id: readString(json['id']),
      firstName: readString(json['firstName']),
      lastName: readString(json['lastName']),
      relationshipType: readStringOrNull(json['relationshipType']),
      dateOfBirth: readDate(json['dateOfBirth']),
      email: readStringOrNull(json['email']),
    );
  }
}

class Person {
  const Person({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.email,
    this.phone,
    this.dateOfBirth,
    this.role = 'teilnehmer',
    this.notes,
    this.children = const [],
    this.parents = const [],
    this.registrations = const [],
  });

  final String id;
  final String firstName;
  final String lastName;
  final String? email;
  final String? phone;
  final DateTime? dateOfBirth;
  final String role;
  final String? notes;
  final List<FamilyMember> children;
  final List<FamilyMember> parents;
  final List<PersonRegistration> registrations;

  String get displayName => '$firstName $lastName'.trim();

  factory Person.fromJson(Map<String, dynamic> json) {
    return Person(
      id: readString(json['id']),
      firstName: readString(json['firstName']),
      lastName: readString(json['lastName']),
      email: readStringOrNull(json['email']),
      phone: readStringOrNull(json['phone']),
      dateOfBirth: readDate(json['dateOfBirth']),
      role: readString(json['role'], 'teilnehmer'),
      notes: readStringOrNull(json['notes']),
      children: asMapList(json['children'])
          .map(FamilyMember.fromJson)
          .toList(growable: false),
      parents: asMapList(json['parents'])
          .map(FamilyMember.fromJson)
          .toList(growable: false),
      registrations: asMapList(json['registrations'])
          .map(PersonRegistration.fromJson)
          .toList(growable: false),
    );
  }
}
