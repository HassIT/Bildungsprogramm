import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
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

  String _fmt(AppLocalizations l, DateTime? value) {
    if (value == null) return l.personEditor_noDate;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}.${two(value.month)}.${value.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return EditorDialogShell(
      title: widget.initial == null
          ? l.personEditor_titleNew
          : l.personEditor_titleEdit,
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
                decoration: InputDecoration(
                  labelText: l.personEditor_firstNameLabel,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l.personEditor_firstNameRequired
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _lastName,
                decoration: InputDecoration(
                  labelText: l.personEditor_lastNameLabel,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l.personEditor_lastNameRequired
                    : null,
              ),
            ),
          ],
        ),
        TextFormField(
          controller: _email,
          decoration: InputDecoration(labelText: l.personEditor_emailLabel),
          keyboardType: TextInputType.emailAddress,
        ),
        TextFormField(
          controller: _phone,
          decoration: InputDecoration(labelText: l.personEditor_phoneLabel),
          keyboardType: TextInputType.phone,
        ),
        DropdownButtonFormField<String>(
          value: _role,
          decoration: InputDecoration(labelText: l.personEditor_roleLabel),
          items: [
            for (final role in _roles)
              DropdownMenuItem(value: role, child: Text(_roleLabel(l, role))),
          ],
          onChanged: (value) => setState(() => _role = value ?? _role),
        ),
        InkWell(
          onTap: _pickDate,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: l.personEditor_birthDateLabel,
            ),
            child: Row(
              children: [
                const Icon(Icons.cake_outlined, size: 18),
                const SizedBox(width: 8),
                Text(_fmt(l, _dateOfBirth)),
              ],
            ),
          ),
        ),
        TextFormField(
          controller: _notes,
          decoration: InputDecoration(labelText: l.personEditor_notesLabel),
          maxLines: 3,
        ),
      ],
    );
  }

  static String _roleLabel(AppLocalizations l, String role) {
    switch (role) {
      case 'eltern':
        return l.personEditor_roleParents;
      case 'kind':
        return l.personEditor_roleChild;
      case 'lehrer':
        return l.personEditor_roleTeacher;
      case 'organisator':
        return l.personEditor_roleOrganizer;
      default:
        return l.personEditor_roleParticipant;
    }
  }
}
