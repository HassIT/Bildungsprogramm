import 'json_utils.dart';

/// Ein im Profil hinterlegter Stellvertreter (darf Buchungen stornieren).
class Deputy {
  const Deputy({
    required this.id,
    required this.displayName,
    this.deputyUserId,
    this.firstName,
    this.lastName,
    this.email,
    this.barcodeCode,
    this.scope = 'all',
    this.eventId,
    this.eventTitle,
    this.createdAt,
  });

  final String id;
  final int? deputyUserId;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? barcodeCode;

  /// `all` = alle Termine, `event` = nur der angegebene Termin.
  final String scope;
  final String? eventId;
  final String? eventTitle;
  final DateTime? createdAt;

  bool get isEventScoped => scope == 'event' && eventId != null;
  String get scopeLabel => isEventScoped
      ? (eventTitle == null ? 'Nur ein Termin' : 'Nur „$eventTitle“')
      : 'Alle Termine';

  factory Deputy.fromJson(Map<String, dynamic> json) {
    return Deputy(
      id: readString(json['id']),
      deputyUserId: readIntOrNull(json['deputyUserId']),
      displayName: readString(json['displayName']),
      firstName: readStringOrNull(json['firstName']),
      lastName: readStringOrNull(json['lastName']),
      email: readStringOrNull(json['email']),
      barcodeCode: readStringOrNull(json['barcodeCode']),
      scope: readString(json['scope'], 'all'),
      eventId: readStringOrNull(json['eventId']),
      eventTitle: readStringOrNull(json['eventTitle']),
      createdAt: readDate(json['createdAt']),
    );
  }
}

/// Person, für die ich als Stellvertreter hinterlegt bin.
class RepresentedPerson {
  const RepresentedPerson({
    required this.linkId,
    required this.userId,
    required this.displayName,
    this.firstName,
    this.lastName,
    this.email,
    this.barcodeCode,
    this.scope = 'all',
    this.eventId,
    this.eventTitle,
    this.enabled = true,
    this.createdAt,
  });

  final String linkId;
  final int userId;
  final String displayName;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? barcodeCode;
  final String scope;
  final String? eventId;
  final String? eventTitle;
  final bool enabled;
  final DateTime? createdAt;

  String get scopeLabel => scope == 'event' && eventId != null
      ? (eventTitle == null ? 'Nur ein Termin' : 'Nur „$eventTitle“')
      : 'Alle Termine';

  factory RepresentedPerson.fromJson(Map<String, dynamic> json) {
    return RepresentedPerson(
      linkId: readString(json['linkId']),
      userId: readInt(json['userId']),
      displayName: readString(json['displayName']),
      firstName: readStringOrNull(json['firstName']),
      lastName: readStringOrNull(json['lastName']),
      email: readStringOrNull(json['email']),
      barcodeCode: readStringOrNull(json['barcodeCode']),
      scope: readString(json['scope'], 'all'),
      eventId: readStringOrNull(json['eventId']),
      eventTitle: readStringOrNull(json['eventTitle']),
      enabled: json['enabled'] != false,
      createdAt: readDate(json['createdAt']),
    );
  }
}

/// Eine Termin-Anmeldung, die ich als Stellvertreter stornieren darf.
class DeputyEventBooking {
  const DeputyEventBooking({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.representedUserId,
    required this.representedName,
    this.startTime,
    this.status = 'angemeldet',
  });

  final String id;
  final String eventId;
  final String eventTitle;
  final int representedUserId;
  final String representedName;
  final DateTime? startTime;
  final String status;

  factory DeputyEventBooking.fromJson(Map<String, dynamic> json) {
    return DeputyEventBooking(
      id: readString(json['id']),
      eventId: readString(json['eventId']),
      eventTitle: readString(json['eventTitle']),
      representedUserId: readInt(json['representedUserId']),
      representedName: readString(json['representedName']),
      startTime: readDate(json['startTime']),
      status: readString(json['status'], 'angemeldet'),
    );
  }
}

/// Eine Kurs-Buchung, die ich als Stellvertreter stornieren darf.
class DeputyCourseBooking {
  const DeputyCourseBooking({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.representedUserId,
    required this.representedName,
    this.status = 'gebucht',
    this.createdAt,
  });

  final String id;
  final String courseId;
  final String courseName;
  final int representedUserId;
  final String representedName;
  final String status;
  final DateTime? createdAt;

  factory DeputyCourseBooking.fromJson(Map<String, dynamic> json) {
    return DeputyCourseBooking(
      id: readString(json['id']),
      courseId: readString(json['courseId']),
      courseName: readString(json['courseName']),
      representedUserId: readInt(json['representedUserId']),
      representedName: readString(json['representedName']),
      status: readString(json['status'], 'gebucht'),
      createdAt: readDate(json['createdAt']),
    );
  }
}

/// Gesamte Stellvertreter-Übersicht des Profils.
class DeputyOverview {
  const DeputyOverview({
    this.barcodeCode = '',
    this.deputiesEnabled = true,
    this.deputies = const [],
    this.represented = const [],
    this.eventBookings = const [],
    this.courseBookings = const [],
  });

  final String barcodeCode;
  final bool deputiesEnabled;
  final List<Deputy> deputies;
  final List<RepresentedPerson> represented;
  final List<DeputyEventBooking> eventBookings;
  final List<DeputyCourseBooking> courseBookings;

  factory DeputyOverview.fromJson(Map<String, dynamic> json) {
    final bookings = json['bookings'];
    final bookingMap = bookings is Map ? bookings : const {};
    return DeputyOverview(
      barcodeCode: readString(json['barcodeCode']),
      deputiesEnabled: json['deputiesEnabled'] != false,
      deputies: asMapList(json['deputies'])
          .map(Deputy.fromJson)
          .toList(growable: false),
      represented: asMapList(json['represented'])
          .map(RepresentedPerson.fromJson)
          .toList(growable: false),
      eventBookings: asMapList(bookingMap['events'])
          .map(DeputyEventBooking.fromJson)
          .toList(growable: false),
      courseBookings: asMapList(bookingMap['courses'])
          .map(DeputyCourseBooking.fromJson)
          .toList(growable: false),
    );
  }
}
