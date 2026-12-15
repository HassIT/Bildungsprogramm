import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'editor_shell.dart';

/// Öffnet den Event-Editor. Liefert `true`, wenn gespeichert wurde.
Future<bool?> showEventEditor(
  BuildContext context, {
  CourseEvent? initial,
  String? presetCourseId,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _EventEditorDialog(initial: initial, presetCourseId: presetCourseId),
  );
}

class _EventEditorDialog extends StatefulWidget {
  const _EventEditorDialog({this.initial, this.presetCourseId});

  final CourseEvent? initial;
  final String? presetCourseId;

  @override
  State<_EventEditorDialog> createState() => _EventEditorDialogState();
}

class _EventEditorDialogState extends State<_EventEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;
  late final TextEditingController _street;
  late final TextEditingController _houseNumber;
  late final TextEditingController _postalCode;
  late final TextEditingController _city;
  late final TextEditingController _maxParticipants;
  late String _status;
  String? _courseId;
  DateTime? _start;
  DateTime? _end;
  late Future<List<Course>> _coursesFuture;
  bool _saving = false;
  bool _geocoding = false;
  bool _geocodeError = false;
  double? _latitude;
  double? _longitude;
  String? _geocodedAddress;
  String? _geocodeStatus;
  String? _error;

  static const _statuses = ['geplant', 'angemeldet', 'stattfinden', 'abgesagt', 'abgeschlossen'];

  @override
  void initState() {
    super.initState();
    final e = widget.initial;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _street = TextEditingController();
    _houseNumber = TextEditingController();
    _postalCode = TextEditingController();
    _city = TextEditingController();
    _parseStoredAddress(e?.address);
    _latitude = e?.latitude;
    _longitude = e?.longitude;
    _maxParticipants = TextEditingController(text: '${e?.maxParticipants ?? 50}');
    _status = e?.status ?? 'geplant';
    _courseId = e?.courseId ?? widget.presetCourseId;
    _start = e?.startTime;
    _end = e?.endTime;
    _geocodedAddress = e?.hasCoordinates == true ? _composedAddress() : null;
    _coursesFuture = context.read<CourseService>().fetchCourses();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _street.dispose();
    _houseNumber.dispose();
    _postalCode.dispose();
    _city.dispose();
    _maxParticipants.dispose();
    super.dispose();
  }

  /// Zerlegt eine gespeicherte Adresse (z. B.
  /// "Karl-Tauchnitz-Straße 12, 04107 Leipzig") in Straße, Hausnummer, PLZ, Ort.
  void _parseStoredAddress(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return;
    final parts = text
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length >= 2) {
      // PLZ mit oder ohne Ort (z. B. "22047" oder "22047 Hamburg").
      final placeMatch = RegExp(r'^(\d{4,5})(?:\s+(.+))?$').firstMatch(parts.last);
      if (placeMatch != null) {
        _postalCode.text = placeMatch.group(1)!;
        final city = placeMatch.group(2)?.trim() ?? '';
        if (city.isNotEmpty) _city.text = city;
        parts.removeLast();
        final streetPart = parts.last;
        final streetMatch = RegExp(r'^(.*?)\s+(\d+\s*[a-zA-Z]?)$').firstMatch(streetPart);
        if (streetMatch != null) {
          _street.text = streetMatch.group(1)!.trim();
          _houseNumber.text = streetMatch.group(2)!.trim();
        } else {
          _street.text = streetPart;
        }
        return;
      }
    }
    // Fallback: "Straße Hausnr. PLZ [Ort]" in einer Zeile.
    final inlineMatch = RegExp(
      r'^(.+?)\s+(\d+\s*[a-zA-Z]?)\s*,?\s+(\d{4,5})(?:\s+(.+))?$',
    ).firstMatch(text);
    if (inlineMatch != null) {
      _street.text = inlineMatch.group(1)!.trim();
      _houseNumber.text = inlineMatch.group(2)!.trim();
      _postalCode.text = inlineMatch.group(3)!;
      final city = inlineMatch.group(4)?.trim() ?? '';
      if (city.isNotEmpty) _city.text = city;
      return;
    }
    // Unbekanntes Format: als Straße übernehmen, damit nichts verloren geht.
    _street.text = text;
  }

  /// Baut die Adresse aus Straße, Hausnummer, PLZ und Ort zusammen.
  String _composedAddress() {
    final line1 = [_street.text.trim(), _houseNumber.text.trim()]
        .where((part) => part.isNotEmpty)
        .join(' ');
    final line2 = [_postalCode.text.trim(), _city.text.trim()]
        .where((part) => part.isNotEmpty)
        .join(' ');
    return [line1, line2].where((part) => part.isNotEmpty).join(', ');
  }

  void _onAddressChanged(String _) {
    if (_geocodeStatus != null) {
      setState(() {
        _geocodeStatus = null;
        _geocodeError = false;
      });
    }
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final current = (isStart ? _start : _end) ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (!mounted) return;
    final value = DateTime(date.year, date.month, date.day, time?.hour ?? 0, time?.minute ?? 0);
    setState(() {
      if (isStart) {
        _start = value;
      } else {
        _end = value;
      }
    });
  }

  /// Ermittelt Koordinaten aus Straße, Hausnummer, PLZ und Ort über die
  /// Geocoding-API. Die Koordinaten bleiben im Hintergrund.
  Future<GeoSearchResult?> _lookupAddress({bool pick = true}) async {
    final query = _composedAddress();
    if (query.isEmpty) {
      setState(() {
        _geocodeStatus = 'Bitte zuerst Straße und PLZ eingeben.';
        _geocodeError = true;
      });
      return null;
    }
    if (_geocoding) return null;

    setState(() {
      _geocoding = true;
      _geocodeStatus = 'Standort wird ermittelt …';
      _geocodeError = false;
    });

    try {
      final results = await context.read<EventService>().searchAddress(query);
      if (!mounted) return null;
      if (_composedAddress() != query) {
        setState(() => _geocoding = false);
        return null;
      }
      if (results.isEmpty) {
        setState(() {
          _geocoding = false;
          _geocodeStatus = 'Keine Adresse gefunden. Bitte Straße, Hausnummer und PLZ prüfen.';
          _geocodeError = true;
        });
        return null;
      }

      var hit = results.first;
      if (pick && results.length > 1) {
        final chosen = await showDialog<GeoSearchResult>(
          context: context,
          builder: (dialogContext) => SimpleDialog(
            title: const Text('Adresse auswählen'),
            children: [
              for (final result in results)
                SimpleDialogOption(
                  onPressed: () => Navigator.of(dialogContext).pop(result),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(result.displayName),
                  ),
                ),
            ],
          ),
        );
        if (chosen == null) {
          if (mounted) {
            setState(() {
              _geocoding = false;
              _geocodeStatus = 'Adressauswahl abgebrochen.';
              _geocodeError = false;
            });
          }
          return null;
        }
        hit = chosen;
      }
      if (!mounted) return null;

      setState(() {
        _geocoding = false;
        _latitude = hit.latitude;
        _longitude = hit.longitude;
        _geocodedAddress = query;
        _geocodeStatus = 'Standort ermittelt (${hit.latitude.toStringAsFixed(4)}, '
            '${hit.longitude.toStringAsFixed(4)})';
        _geocodeError = false;
      });
      return hit;
    } catch (e) {
      if (!mounted) return null;
      setState(() {
        _geocoding = false;
        _geocodeStatus = 'Standort konnte nicht ermittelt werden: $e';
        _geocodeError = true;
      });
      return null;
    }
  }

  Future<void> _save() async {
    if (_saving || _geocoding) return;
    if (!_formKey.currentState!.validate()) return;
    if (_courseId == null || _courseId!.isEmpty) {
      setState(() => _error = 'Bitte einen Kurs auswählen.');
      return;
    }
    if (_start == null) {
      setState(() => _error = 'Bitte einen Startzeitpunkt wählen.');
      return;
    }

    // Adresse aus Straße, Hausnummer, PLZ und Ort in Koordinaten umwandeln.
    final address = _composedAddress();
    if (address.isNotEmpty) {
      final needsLookup = _latitude == null ||
          _longitude == null ||
          _geocodedAddress != address;
      if (needsLookup) {
        final hit = await _lookupAddress(pick: false);
        if (!mounted) return;
        if (hit == null && (_latitude == null || _longitude == null)) {
          setState(() {
            _error = 'Adresse konnte nicht gefunden werden. '
                'Bitte Straße, Hausnummer und PLZ prüfen.';
          });
          return;
        }
      }
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    final body = <String, dynamic>{
      'courseId': _courseId,
      'title': _title.text.trim(),
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'location': _location.text.trim().isEmpty ? null : _location.text.trim(),
      'address': address.isEmpty ? null : address,
      'latitude': _latitude,
      'longitude': _longitude,
      'startTime': _start!.toIso8601String(),
      'endTime': _end?.toIso8601String(),
      'maxParticipants': int.tryParse(_maxParticipants.text.trim()) ?? 0,
      'status': _status,
    };

    try {
      final service = context.read<EventService>();
      final initial = widget.initial;
      if (initial == null) {
        await service.create(body);
      } else {
        await service.update(initial.id, body);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _fmt(DateTime? value) {
    if (value == null) return 'Kein Datum';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}.${two(value.month)}.${value.year} ${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return EditorDialogShell(
      title: widget.initial == null ? 'Neuen Termin anlegen' : 'Termin pflegen',
      saving: _saving || _geocoding,
      error: _error,
      onSave: _save,
      formKey: _formKey,
      children: [
        FutureBuilder<List<Course>>(
          future: _coursesFuture,
          builder: (context, snapshot) {
            final courses = snapshot.data ?? const <Course>[];
            final ids = courses.map((c) => c.id).toSet();
            final value = ids.contains(_courseId) ? _courseId : null;
            return DropdownButtonFormField<String>(
              value: value,
              decoration: const InputDecoration(labelText: 'Kurs *'),
              items: [
                for (final course in courses)
                  DropdownMenuItem(value: course.id, child: Text(course.name)),
              ],
              onChanged: snapshot.connectionState == ConnectionState.done
                  ? (v) => setState(() => _courseId = v)
                  : null,
              validator: (v) => (v == null || v.isEmpty) ? 'Kurs wählen' : null,
            );
          },
        ),
        TextFormField(
          controller: _title,
          decoration: const InputDecoration(labelText: 'Titel *'),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Titel ist erforderlich' : null,
        ),
        TextFormField(
          controller: _description,
          decoration: const InputDecoration(labelText: 'Beschreibung'),
          maxLines: 3,
        ),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _location,
                decoration: const InputDecoration(labelText: 'Ort / Raum'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _maxParticipants,
                decoration: const InputDecoration(labelText: 'Max. Teilnehmer'),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _street,
                decoration: const InputDecoration(labelText: 'Straße'),
                onChanged: _onAddressChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 1,
              child: TextFormField(
                controller: _houseNumber,
                decoration: const InputDecoration(labelText: 'Hausnr.'),
                onChanged: _onAddressChanged,
              ),
            ),
          ],
        ),
        Row(
          children: [
            SizedBox(
              width: 130,
              child: TextFormField(
                controller: _postalCode,
                decoration: const InputDecoration(labelText: 'PLZ'),
                keyboardType: TextInputType.number,
                onChanged: _onAddressChanged,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _city,
                decoration: const InputDecoration(labelText: 'Ort (optional)'),
                onChanged: _onAddressChanged,
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: TextButton.icon(
                onPressed: _geocoding || _saving
                    ? null
                    : () => _lookupAddress(pick: false),
                icon: _geocoding
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_searching_outlined, size: 18),
                label: const Text('Standort'),
              ),
            ),
          ],
        ),
        if (_geocodeStatus != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                _geocodeError ? Icons.error_outline : Icons.check_circle_outline,
                size: 16,
                color: _geocodeError
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _geocodeStatus!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _geocodeError
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            ],
          ),
        _DateTimeField(
          label: 'Beginn *',
          value: _fmt(_start),
          onTap: () => _pickDateTime(isStart: true),
        ),
        _DateTimeField(
          label: 'Ende',
          value: _fmt(_end),
          onTap: () => _pickDateTime(isStart: false),
        ),
        DropdownButtonFormField<String>(
          value: _status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: [
            for (final status in _statuses)
              DropdownMenuItem(value: status, child: Text(_statusLabel(status))),
          ],
          onChanged: (value) => setState(() => _status = value ?? _status),
        ),
      ],
    );
  }

  static String _statusLabel(String value) {
    switch (value) {
      case 'angemeldet':
        return 'Angemeldet';
      case 'stattfinden':
        return 'Findet statt';
      case 'abgesagt':
        return 'Abgesagt';
      case 'abgeschlossen':
        return 'Abgeschlossen';
      default:
        return 'Geplant';
    }
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Row(
          children: [
            const Icon(Icons.event_outlined, size: 18),
            const SizedBox(width: 8),
            Text(value),
          ],
        ),
      ),
    );
  }
}
