/// Persistierter Benutzer mit Token und Geolocation-Daten.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.avatarPath,
    this.verstandeneSprachen = const ['de'],
    this.role = 'teilnehmer',
    this.barcodeCode,
    this.deputiesEnabled = true,
    this.authToken,
  });

  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? avatarPath;
  final List<String> verstandeneSprachen;
  final String role;
  final String? barcodeCode;
  final bool deputiesEnabled;
  final String? authToken;

  String get displayName {
    final parts = [firstName, lastName].where((s) => (s ?? '').isNotEmpty).toList();
    return parts.join(' ').trim();
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'avatarPath': avatarPath,
        'verstandeneSprachen': verstandeneSprachen,
        'role': role,
        'barcodeCode': barcodeCode,
        'deputiesEnabled': deputiesEnabled,
        'authToken': authToken,
      };
}
