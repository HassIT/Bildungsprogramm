import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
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
  static const _newCategoryValue = '__new_category__';

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  late final TextEditingController _newCategory;
  late final TextEditingController _targetGroup;
  late final TextEditingController _maxParticipants;
  late final TextEditingController _minAge;
  late final TextEditingController _maxAge;
  late String _status;
  late String _selectedCategory;
  List<CourseCategory> _categories = const [];
  bool _saving = false;
  bool _checkingCategory = false;
  CategoryCheck? _categoryCheck;
  String? _categoryCheckError;
  Timer? _checkDebounce;
  String? _error;

  static const _statuses = ['geplant', 'abgesagt'];

  @override
  void initState() {
    super.initState();
    final c = widget.initial;
    _name = TextEditingController(text: c?.name ?? '');
    _description = TextEditingController(text: c?.description ?? '');
    _newCategory = TextEditingController();
    _selectedCategory = (c?.category ?? 'allgemein').trim();
    _targetGroup = TextEditingController(text: c?.targetGroup ?? 'alle');
    _maxParticipants = TextEditingController(text: '${c?.maxParticipants ?? 30}');
    _minAge = TextEditingController(text: '${c?.minAge ?? 0}');
    _maxAge = TextEditingController(text: '${c?.maxAge ?? 100}');
    _status = c?.status ?? 'geplant';
    _loadCategories();
  }

  @override
  void dispose() {
    _checkDebounce?.cancel();
    _name.dispose();
    _description.dispose();
    _newCategory.dispose();
    _targetGroup.dispose();
    _maxParticipants.dispose();
    _minAge.dispose();
    _maxAge.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await context.read<CourseService>().fetchCategories();
      if (!mounted) return;
      setState(() => _categories = categories);
    } catch (_) {
      // Ohne Kategorienliste bleibt die bisherige Eingabe nutzbar.
    }
  }

  List<CourseCategory> get _dropdownCategories {
    final list = [..._categories];
    if (_selectedCategory != _newCategoryValue &&
        _selectedCategory.isNotEmpty &&
        !list.any(
          (cat) => cat.name.toLowerCase() == _selectedCategory.toLowerCase(),
        )) {
      list.add(
        CourseCategory(
          id: widget.initial?.categoryId ?? 0,
          name: _selectedCategory,
          status: widget.initial?.categoryStatus ?? 'geprueft',
        ),
      );
    }
    return list;
  }

  CourseCategory? get _selectedExistingCategory {
    for (final cat in _categories) {
      if (cat.name.toLowerCase() == _selectedCategory.toLowerCase()) return cat;
    }
    return null;
  }

  void _onCategorySelected(String? value) {
    if (value == null) return;
    _checkDebounce?.cancel();
    setState(() {
      _selectedCategory = value;
      _categoryCheck = null;
      _categoryCheckError = null;
      _checkingCategory = false;
    });
  }

  void _onNewCategoryChanged(String value) {
    _checkDebounce?.cancel();
    final query = value.trim();
    if (query.isEmpty) {
      setState(() {
        _checkingCategory = false;
        _categoryCheck = null;
        _categoryCheckError = null;
      });
      return;
    }
    setState(() {
      _checkingCategory = true;
      _categoryCheck = null;
      _categoryCheckError = null;
    });
    // Kurz warten, damit nicht bei jedem Tastendruck eine Anfrage läuft.
    _checkDebounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted || _selectedCategory != _newCategoryValue) return;
      _checkCategory(query);
    });
  }

  Future<void> _checkCategory(String query) async {
    try {
      final result = await context.read<CourseService>().checkCategory(query);
      if (!mounted ||
          _selectedCategory != _newCategoryValue ||
          _newCategory.text.trim() != query) {
        return;
      }
      setState(() {
        _checkingCategory = false;
        _categoryCheck = result;
        _categoryCheckError = null;
      });
    } catch (e) {
      if (!mounted ||
          _selectedCategory != _newCategoryValue ||
          _newCategory.text.trim() != query) {
        return;
      }
      setState(() {
        _checkingCategory = false;
        _categoryCheck = null;
        _categoryCheckError = 'Kategorie konnte nicht geprüft werden: $e';
      });
    }
  }

  Future<void> _save() async {
    _checkDebounce?.cancel();
    if (!_formKey.currentState!.validate()) return;
    final isNewCategory = _selectedCategory == _newCategoryValue;
    final category = isNewCategory
        ? _newCategory.text.trim()
        : _selectedCategory.trim();

    setState(() {
      _saving = true;
      _error = null;
    });

    final body = <String, dynamic>{
      'name': _name.text.trim(),
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'category': category.isEmpty ? 'allgemein' : category,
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

  Widget _categoryStatusWidget(BuildContext context) {
    final theme = Theme.of(context);
    Widget line(IconData icon, Color color, String text) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      );
    }

    if (_checkingCategory) {
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text(
              'Kategorie wird geprüft …',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }
    if (_categoryCheckError != null) {
      return line(Icons.error_outline, theme.colorScheme.error, _categoryCheckError!);
    }
    final check = _categoryCheck;
    if (check != null) {
      if (!check.exists) {
        return line(
          Icons.pending_actions_outlined,
          Colors.orange.shade800,
          'Neue Kategorie – wird beim Speichern zur Prüfung markiert. '
              'Alle anderen Angaben werden erfasst.',
        );
      }
      switch (check.status) {
        case 'geprueft':
          return line(
            Icons.check_circle_outline,
            theme.colorScheme.primary,
            'Kategorie vorhanden (geprüft).',
          );
        case 'abgelehnt':
          return line(
            Icons.error_outline,
            theme.colorScheme.error,
            'Kategorie vorhanden, wurde aber abgelehnt.',
          );
        default:
          return line(
            Icons.pending_actions_outlined,
            Colors.orange.shade800,
            'Kategorie existiert bereits und ist noch zur Prüfung markiert.',
          );
      }
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = _dropdownCategories;
    final isNewCategory = _selectedCategory == _newCategoryValue;
    final existingCategory = _selectedExistingCategory;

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
        DropdownButtonFormField<String>(
          value: _selectedCategory,
          decoration: const InputDecoration(labelText: 'Kategorie'),
          items: [
            for (final category in categories)
              DropdownMenuItem(
                value: category.name,
                child: Text(
                  category.isPending
                      ? '${Fmt.capitalize(category.name)} (zur Prüfung)'
                      : Fmt.capitalize(category.name),
                ),
              ),
            const DropdownMenuItem(
              value: _newCategoryValue,
              child: Text('Neue Kategorie …'),
            ),
          ],
          onChanged: _onCategorySelected,
        ),
        if (!isNewCategory &&
            existingCategory != null &&
            existingCategory.isPending)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.pending_actions_outlined, size: 16, color: Colors.orange.shade800),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Diese Kategorie ist noch zur Prüfung markiert.',
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.orange.shade800),
                ),
              ),
            ],
          ),
        if (isNewCategory) ...[
          TextFormField(
            controller: _newCategory,
            decoration: const InputDecoration(
              labelText: 'Neue Kategorie *',
              hintText: 'Name der neuen Kategorie',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Kategoriename ist erforderlich' : null,
            onChanged: _onNewCategoryChanged,
          ),
          _categoryStatusWidget(context),
        ],
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _targetGroup,
                decoration: const InputDecoration(labelText: 'Zielgruppe'),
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
            if (_status == 'geschlossen')
              const DropdownMenuItem(
                value: 'geschlossen',
                enabled: false,
                child: Text('Geschlossen (max. Teilnehmer erreicht)'),
              ),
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
      case 'abgesagt':
        return 'Abgesagt';
      case 'geschlossen':
        return 'Geschlossen';
      default:
        return 'Geplant';
    }
  }
}
