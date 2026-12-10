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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_courseId == null || _courseId!.isEmpty) {
      setState(() => _error = 'Bitte einen Kurs auswählen.');
      return;
    }
    if (_start == null) {
      setState(() => _error = 'Bitte einen Startzeitpunkt wählen.');
      return;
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
      saving: _saving,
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
        TextFormField(
          controller: _address,
          decoration: const InputDecoration(labelText: 'Adresse'),
        ),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _latitude,
                decoration: const InputDecoration(labelText: 'Breitengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _longitude,
                decoration: const InputDecoration(labelText: 'Längengrad'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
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
