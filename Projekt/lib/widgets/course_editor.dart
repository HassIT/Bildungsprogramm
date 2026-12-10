import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'editor_shell.dart';

/// Öffnet den Kurs-Editor. Liefert `true`, wenn gespeichert wurde.
Future<bool?> showCourseEditor(BuildContext context, {Course? initial}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _CourseEditorDialog(initial: initial),
  );
}

class _CourseEditorDialog extends StatefulWidget {
  const _CourseEditorDialog({this.initial});

  final Course? initial;

  @override
  State<_CourseEditorDialog> createState() => _CourseEditorDialogState();
}

class _CourseEditorDialogState extends State<_CourseEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _targetGroup;
  late final TextEditingController _maxParticipants;
  late final TextEditingController _minAge;
  late final TextEditingController _maxAge;
  late String _status;
  bool _saving = false;
  String? _error;

  static const _statuses = ['entwurf', 'aktiv', 'pausiert', 'beendet'];

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    _name = TextEditingController(text: c?.name ?? '');
    _description = TextEditingController(text: c?.description ?? '');
    _category = TextEditingController(text: c?.category ?? 'allgemein');
    _targetGroup = TextEditingController(text: c?.targetGroup ?? 'alle');
    _maxParticipants = TextEditingController(text: '${c?.maxParticipants ?? 30}');
    _minAge = TextEditingController(text: '${c?.minAge ?? 0}');
    _maxAge = TextEditingController(text: '${c?.maxAge ?? 100}');
    _status = c?.status ?? 'entwurf';
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _category.dispose();
    _targetGroup.dispose();
    _maxParticipants.dispose();
    _minAge.dispose();
    _maxAge.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final body = <String, dynamic>{
      'name': _name.text.trim(),
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'category': _category.text.trim(),
      'targetGroup': _targetGroup.text.trim(),
      'maxParticipants': int.tryParse(_maxParticipants.text.trim()) ?? 0,
      'minAge': int.tryParse(_minAge.text.trim()) ?? 0,
      'maxAge': int.tryParse(_maxAge.text.trim()) ?? 100,
      'status': _status,
    };

    try {
      final service = context.read<CourseService>();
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

  @override
  Widget build(BuildContext context) {
    return EditorDialogShell(
      title: widget.initial == null ? 'Neuen Kurs anlegen' : 'Kurs pflegen',
      saving: _saving,
      error: _error,
      onSave: _save,
      formKey: _formKey,
      children: [
        TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Name *'),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Name ist erforderlich' : null,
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
                controller: _category,
                decoration: const InputDecoration(labelText: 'Kategorie'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _targetGroup,
                decoration: const InputDecoration(labelText: 'Zielgruppe'),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _maxParticipants,
                decoration: const InputDecoration(labelText: 'Max. Teilnehmer'),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _minAge,
                decoration: const InputDecoration(labelText: 'Min. Alter'),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _maxAge,
                decoration: const InputDecoration(labelText: 'Max. Alter'),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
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
      case 'aktiv':
        return 'Aktiv';
      case 'pausiert':
        return 'Pausiert';
      case 'beendet':
        return 'Beendet';
      default:
        return 'Entwurf';
    }
  }
}
