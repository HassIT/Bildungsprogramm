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
  late final TextEditingController _address;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _maxParticipants;
  late String _status;
  String? _courseId;
  DateTime? _start;
  DateTime? _end;
  late Future<List<Course>> _coursesFuture;
  bool _saving = false;
  bool _geocoding = false;
  bool _geocodeError = false;
  bool _coordsManual = false;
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
    _address = TextEditingController(text: e?.address ?? '');
    _latitude = TextEditingController(text: e?.latitude?.toString() ?? '');
    _longitude = TextEditingController(text: e?.longitude?.toString() ?? '');
    _maxParticipants = TextEditingController(text: '${e?.maxParticipants ?? 50}');
    _status = e?.status ?? 'geplant';
    _courseId = e?.courseId ?? widget.presetCourseId;
    _start = e?.startTime;
    _end = e?.endTime;
    _geocodedAddress = e?.address?.trim();
    _coursesFuture = context.read<CourseService>().fetchCourses();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _address.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _maxParticipants.dispose();
    super.dispose();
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

  /// Ermittelt Koordinaten zur eingegebenen Adresse über die Geocoding-API.
  Future<GeoSearchResult?> _lookupAddress({bool pick = true}) async {
    final query = _address.text.trim();
    if (query.isEmpty) {
      setState(() {
        _geocodeStatus = 'Bitte zuerst eine Adresse eingeben.';
        _geocodeError = true;
      });
      return null;
    }
    if (_geocoding) return null;

    setState(() {
      _geocoding = true;
      _geocodeStatus = 'Adresse wird über OpenStreetMap gesucht …';
      _geocodeError = false;
    });

    try {
      final results = await context.read<EventService>().searchAddress(query);
      if (!mounted) return null;
      if (_address.text.trim() != query) {
        setState(() => _geocoding = false);
        return null;
      }
      if (results.isEmpty) {
        setState(() {
          _geocoding = false;
          _geocodeStatus = 'Keine Adresse gefunden. Bitte Schreibweise prüfen.';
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
        _latitude.text = hit.latitude.toStringAsFixed(6);
        _longitude.text = hit.longitude.toStringAsFixed(6);
        _coordsManual = false;
        _geocodedAddress = _address.text.trim();
        _geocodeStatus = 'Gefunden: ${hit.displayName}';
        _geocodeError = false;
      });
      return hit;
    } catch (e) {
      if (!mounted) return null;
      setState(() {
        _geocoding = false;
        _geocodeStatus = 'Adresse konnte nicht ermittelt werden: $e';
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

    // Falls eine Adresse angegeben ist, aber noch keine passenden Koordinaten
    // vorliegen, diese vor dem Speichern automatisch ermitteln.
    final address = _address.text.trim();
    final hasCoords = double.tryParse(_latitude.text.trim()) != null &&
        double.tryParse(_longitude.text.trim()) != null;
    if (address.isNotEmpty) {
      final needsLookup =
          !hasCoords || (!_coordsManual && _geocodedAddress != address);
      if (needsLookup) {
        final hit = await _lookupAddress(pick: false);
        if (!mounted) return;
        final nowHasCoords = hit != null ||
            (double.tryParse(_latitude.text.trim()) != null &&
                double.tryParse(_longitude.text.trim()) != null);
        if (!nowHasCoords) {
          setState(() {
            _error = 'Adresse konnte nicht in Koordinaten umgewandelt werden. '
                'Bitte Adresse prüfen oder Koordinaten manuell eingeben.';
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
      'address': _address.text.trim().isEmpty ? null : _address.text.trim(),
      'latitude': _latitude.text.trim().isEmpty ? null : double.tryParse(_latitude.text.trim()),
      'longitude': _longitude.text.trim().isEmpty ? null : double.tryParse(_longitude.text.trim()),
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Adresse',
                  hintText: 'Straße, Hausnummer, PLZ, Ort',
                ),
                onChanged: (_) {
                  if (_geocodeStatus != null) {
                    setState(() {
                      _geocodeStatus = null;
                      _geocodeError = false;
                    });
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: FilledButton.tonalIcon(
                onPressed: _geocoding || _saving ? null : () => _lookupAddress(),
                icon: _geocoding
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_searching_outlined),
                label: const Text('Suchen'),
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
                size: 18,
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
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _latitude,
                decoration: const InputDecoration(labelText: 'Breitengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (_) => _coordsManual = true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _longitude,
                decoration: const InputDecoration(labelText: 'Längengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                onChanged: (_) => _coordsManual = true,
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
