import 'json_utils.dart';

/// Anmeldestatus des angemeldeten Benutzers zu einer Veranstaltung.
class EventBookingState {
  const EventBookingState({
    required this.eventId,
    this.registered = false,
    this.status,
    this.registrationId,
  });

  final String eventId;
  final bool registered;
  final String? status;
  final String? registrationId;

  bool get isWaitlisted => status == 'warteliste';
  bool get isConfirmed => status == 'bestaetigt';

  factory EventBookingState.fromJson(Map<String, dynamic> json) {
    return EventBookingState(
      eventId: readString(json['eventId']),
      registered: readBool(json['registered']),
      status: readStringOrNull(json['status']),
      registrationId: readStringOrNull(json['registrationId']),
    );
  }
}
