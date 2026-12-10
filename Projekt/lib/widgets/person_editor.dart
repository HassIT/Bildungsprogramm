import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'editor_shell.dart';

/// Öffnet den Personen-Editor. Liefert `true`, wenn gespeichert wurde.
Future<bool?> showPersonEditor(BuildContext context, {Person? initial}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _PersonEditorDialog(initial: initial),
  );
}

class _PersonEditorDialog extends StatefulWidget {
  const _PersonEditorDialog({this.initial});

  final Person? initial;

  @override
  State<_PersonEditorDialog> createState() => _PersonEditorDialogState();
}

class _PersonEditorDialogState extends State<_PersonEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstName;
  late final TextEditingController _lastName;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _notes;
  late String _role;
  DateTime? _dateOfBirth;
  bool _saving = false;
  String? _error;

  static const _roles = ['teilnehmer', 'eltern', 'kind', 'lehrer', 'organisator'];

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _firstName = TextEditingController(text: p?.firstName ?? '');
    _lastName = TextEditingController(text: p?.lastName ?? '');
    _email = TextEditingController(text: p?.email ?? '');
    _phone = TextEditingController(text: p?.phone ?? '');
    _notes = TextEditingController(text: p?.notes ?? '');
    _role = _roles.contains(p?.role) ? p!.role : 'teilnehmer';
    _dateOfBirth = p?.dateOfBirth;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2015),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date != null) setState(() => _dateOfBirth = date);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final body = <String, dynamic>{
      'firstName': _firstName.text.trim(),
      'lastName': _lastName.text.trim(),
      'email': _email.text.trim().isEmpty ? null : _email.text.trim(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'dateOfBirth': _dateOfBirth?.toIso8601String(),
      'role': _role,
      'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    };

    try {
      final service = context.read<PersonService>();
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
    return '${two(value.day)}.${two(value.month)}.${value.year}';
  }

  @override
  Widget build(BuildContext context) {
    return EditorDialogShell(
      title: widget.initial == null ? 'Neue Person anlegen' : 'Person pflegen',
      saving: _saving,
      error: _error,
      onSave: _save,
      formKey: _formKey,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _firstName,
                decoration: const InputDecoration(labelText: 'Vorname *'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Vorname ist erforderlich' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _lastName,
                decoration: const InputDecoration(labelText: 'Nachname *'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nachname ist erforderlich' : null,
              ),
            ),
          ],
        ),
        TextFormField(
          controller: _email,
          decoration: const InputDecoration(labelText: 'E-Mail'),
          keyboardType: TextInputType.emailAddress,
        ),
        TextFormField(
          controller: _phone,
          decoration: const InputDecoration(labelText: 'Telefon'),
          keyboardType: TextInputType.phone,
        ),
        DropdownButtonFormField<String>(
          value: _role,
          decoration: const InputDecoration(labelText: 'Rolle'),
          items: [
            for (final role in _roles)
              DropdownMenuItem(value: role, child: Text(_roleLabel(role))),
          ],
          onChanged: (value) => setState(() => _role = value ?? _role),
        ),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: const InputDecoration(labelText: 'Geburtsdatum'),
            child: Row(
              children: [
                const Icon(Icons.cake_outlined, size: 18),
                const SizedBox(width: 8),
                Text(_fmt(_dateOfBirth)),
              ],
            ),
          ),
        ),
        TextFormField(
          controller: _notes,
          decoration: const InputDecoration(labelText: 'Notizen'),
          maxLines: 3,
        ),
      ],
    );
  }

  static String _roleLabel(String role) {
    switch (role) {
      case 'eltern':
        return 'Eltern';
      case 'kind':
        return 'Kind';
      case 'lehrer':
        return 'Lehrer';
      case 'organisator':
        return 'Organisator';
      default:
        return 'Teilnehmer';
    }
  }
}
