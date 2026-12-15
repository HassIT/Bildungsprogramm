import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'editor_shell.dart';
import 'media_picker.dart';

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
  String? _savedEventId;
  PickedFile? _thumbnailFile;
  bool _removeThumbnail = false;
  final List<_PendingDocument> _pendingDocuments = [];
  final Set<String> _deletedDocumentIds = {};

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
    _savedEventId = e?.id;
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

  Future<void> _pickThumbnail() async {
    try {
      final file = await pickImage();
      if (!mounted || file == null) return;
      setState(() {
        _thumbnailFile = file;
        _removeThumbnail = false;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Bild konnte nicht ausgewählt werden: $e');
    }
  }

  void _clearThumbnail() {
    setState(() {
      _thumbnailFile = null;
      _removeThumbnail = widget.initial?.thumbnailPath != null;
    });
  }

  Future<void> _addDocuments() async {
    try {
      final files = await pickDocuments();
      if (!mounted || files.isEmpty) return;
      for (final file in files) {
        if (!mounted) return;
        final result = await showDialog<_PendingDocument>(
          context: context,
          builder: (_) => _DocumentDialog(file: file),
        );
        if (!mounted) return;
        if (result == null) continue;
        setState(() => _pendingDocuments.add(result));
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Dokument konnte nicht ausgewählt werden: $e');
    }
  }

  Widget _buildThumbnail(BuildContext context) {
    final theme = Theme.of(context);
    final service = context.read<EventService>();
    final existingUrl = (!_removeThumbnail && widget.initial?.thumbnailPath != null)
        ? service.mediaUrl(widget.initial!.thumbnailPath)
        : null;
    final file = _thumbnailFile;

    Widget preview;
    if (file != null) {
      preview = Image.memory(file.bytes, fit: BoxFit.cover, height: 160, width: double.infinity);
    } else if (existingUrl != null) {
      preview = Image.network(
        existingUrl,
        fit: BoxFit.cover,
        height: 160,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      );
    } else {
      preview = Container(
        height: 90,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          'Kein Thumbnail ausgewählt',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Thumbnail', style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        ClipRRect(borderRadius: BorderRadius.circular(10), child: preview),
        const SizedBox(height: 6),
        Row(
          children: [
            TextButton.icon(
              onPressed: _saving ? null : _pickThumbnail,
              icon: const Icon(Icons.image_outlined, size: 18),
              label: Text(file == null && existingUrl == null ? 'Bild auswählen' : 'Bild ersetzen'),
            ),
            if (file != null || existingUrl != null)
              TextButton.icon(
                onPressed: _saving ? null : _clearThumbnail,
                icon: const Icon(Icons.delete_outline, size: 18),
                label: const Text('Entfernen'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildDocuments(BuildContext context) {
    final theme = Theme.of(context);
    final existing = (widget.initial?.documents ?? const <EventDocument>[])
        .where((document) => !_deletedDocumentIds.contains(document.id))
        .toList();

    Widget tile({
      required String title,
      String? description,
      String? fileName,
      String? size,
      required VoidCallback onDelete,
    }) {
      return Card(
        margin: const EdgeInsets.only(bottom: 6),
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.description_outlined),
          title: Text(title),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (description != null && description.trim().isNotEmpty)
                Text(description),
              if (fileName != null)
                Text(
                  [fileName, if (size != null && size.isNotEmpty) size].join(' · '),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          trailing: IconButton(
            tooltip: 'Dokument entfernen',
            onPressed: _saving ? null : onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Dokumente zum Inhalt', style: theme.textTheme.labelLarge),
        const SizedBox(height: 6),
        for (final document in existing)
          tile(
            title: document.title,
            description: document.description,
            fileName: document.fileName,
            size: document.formattedSize,
            onDelete: () => setState(() => _deletedDocumentIds.add(document.id)),
          ),
        for (final pending in _pendingDocuments)
          tile(
            title: pending.title,
            description: pending.description,
            fileName: pending.file.name,
            size: pending.file.formattedSize,
            onDelete: () => setState(() => _pendingDocuments.remove(pending)),
          ),
        if (existing.isEmpty && _pendingDocuments.isEmpty)
          Text(
            'Noch keine Dokumente hinterlegt.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: _saving ? null : _addDocuments,
          icon: const Icon(Icons.attach_file),
          label: const Text('Dokument hinzufügen'),
        ),
      ],
    );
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
      if (_savedEventId == null) {
        final created = await service.create(body);
        _savedEventId = created.id;
      } else {
        await service.update(_savedEventId!, body);
      }

      final eventId = _savedEventId!;
      if (_removeThumbnail) {
        await service.deleteThumbnail(eventId);
        _removeThumbnail = false;
      }
      final thumbnail = _thumbnailFile;
      if (thumbnail != null) {
        await service.uploadThumbnail(eventId, thumbnail);
        if (mounted) setState(() => _thumbnailFile = null);
      }
      for (final documentId in _deletedDocumentIds.toList()) {
        await service.deleteDocument(eventId, documentId);
        if (mounted) setState(() => _deletedDocumentIds.remove(documentId));
      }
      for (final pending in _pendingDocuments.toList()) {
        await service.addDocument(
          eventId,
          pending.file,
          title: pending.title,
          description: pending.description,
        );
        if (mounted) setState(() => _pendingDocuments.remove(pending));
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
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
        _buildThumbnail(context),
        _buildDocuments(context),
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


/// Ein noch nicht hochgeladenes Dokument inklusive Titel/Beschreibung.
class _PendingDocument {
  const _PendingDocument({
    required this.file,
    required this.title,
    this.description,
  });

  final PickedFile file;
  final String title;
  final String? description;
}

class _DocumentDialog extends StatefulWidget {
  const _DocumentDialog({required this.file});

  final PickedFile file;

  @override
  State<_DocumentDialog> createState() => _DocumentDialogState();
}

class _DocumentDialogState extends State<_DocumentDialog> {
  late final TextEditingController _title;
  late final TextEditingController _description;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: _baseName(widget.file.name));
    _description = TextEditingController();
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  static String _baseName(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Dokument hinzufügen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.file.name} · ${widget.file.formattedSize}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Titel'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Inhalt / Beschreibung',
                hintText: 'Was steht in dem Dokument?',
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () {
            final title = _title.text.trim().isEmpty
                ? _baseName(widget.file.name)
                : _title.text.trim();
            Navigator.of(context).pop(_PendingDocument(
              file: widget.file,
              title: title,
              description: _description.text.trim().isEmpty
                  ? null
                  : _description.text.trim(),
            ));
          },
          child: const Text('Hinzufügen'),
        ),
      ],
    );
  }
}
