import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import 'media_picker.dart';

/// Profilkarte mit Barcode/QR-Code und Stellvertreter-Regelung.
class DeputyProfileCard extends StatefulWidget {
  const DeputyProfileCard({super.key});

  @override
  State<DeputyProfileCard> createState() => _DeputyProfileCardState();
}

class _DeputyProfileCardState extends State<DeputyProfileCard> {
  DeputyOverview? _overview;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final overview = await context.read<DeputyService>().fetchOverview();
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Barcode/Stellvertreter konnten nicht geladen werden: $e';
        _loading = false;
      });
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleEnabled(bool enabled) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await context.read<DeputyService>().setEnabled(enabled);
      await _load(silent: true);
      _snack(enabled
          ? 'Stellvertreter-Regelung aktiviert.'
          : 'Stellvertreter-Regelung deaktiviert.');
    } catch (e) {
      _snack('Einstellung konnte nicht gespeichert werden: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addByPhoto() async {
    if (_busy) return;
    PickedFile? file;
    try {
      file = await pickImage();
    } catch (e) {
      _snack('Bild konnte nicht ausgewählt werden: $e');
      return;
    }
    if (!mounted || file == null) return;

    final request = await showDialog<_DeputyRequest>(
      context: context,
      builder: (_) => _AddDeputyDialog(file: file),
    );
    if (!mounted || request == null) return;

    setState(() => _busy = true);
    try {
      final deputy = await context
          .read<DeputyService>()
          .addByBarcodePhoto(file, eventId: request.eventId);
      await _load(silent: true);
      _snack('${deputy.displayName} ist jetzt als Stellvertreter hinterlegt '
          '(${deputy.scopeLabel}).');
    } catch (e) {
      _snack('Stellvertreter konnte nicht hinzugefügt werden: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addByCode() async {
    if (_busy) return;
    final request = await showDialog<_DeputyRequest>(
      context: context,
      builder: (_) => const _AddDeputyDialog(),
    );
    if (!mounted || request == null) return;

    setState(() => _busy = true);
    try {
      final deputy = await context
          .read<DeputyService>()
          .addByCode(request.code ?? '', eventId: request.eventId);
      await _load(silent: true);
      _snack('${deputy.displayName} ist jetzt als Stellvertreter hinterlegt '
          '(${deputy.scopeLabel}).');
    } catch (e) {
      _snack('Stellvertreter konnte nicht hinzugefügt werden: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _removeDeputy(Deputy deputy) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await context.read<DeputyService>().remove(deputy.id);
      await _load(silent: true);
      _snack('${deputy.displayName} wurde als Stellvertreter entfernt.');
    } catch (e) {
      _snack('Stellvertreter konnte nicht entfernt werden: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancelRepresented({
    required String title,
    required String representedName,
    required Future<void> Function() cancel,
  }) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Buchung stornieren?'),
        content: Text(
          'Soll „$title“ für $representedName als Stellvertreter storniert werden?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Abbrechen'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Stornieren'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _busy = true);
    try {
      await cancel();
      await _load(silent: true);
      _snack('Buchung für $representedName wurde storniert.');
    } catch (e) {
      _snack('Stornierung fehlgeschlagen: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.qr_code_2, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Mein Barcode & Stellvertreter',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: 'Aktualisieren',
                  onPressed: _loading || _busy ? null : _load,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_error!),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _load,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Erneut versuchen'),
                  ),
                ],
              )
            else
              _buildContent(context, theme, _overview!),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    ThemeData theme,
    DeputyOverview overview,
  ) {
    final service = context.read<DeputyService>();
    final hasBookings = overview.eventBookings.isNotEmpty ||
        overview.courseBookings.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (overview.barcodeCode.isNotEmpty) ...[
          Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Image.network(
                service.barcodeQrUrl(overview.barcodeCode),
                width: 180,
                height: 180,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const SizedBox(
                  width: 180,
                  height: 180,
                  child: Center(
                    child: Icon(Icons.qr_code_2, size: 80, color: Colors.black54),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: SelectableText(
              overview.barcodeCode,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              'Dieser Code ist eindeutig für dein Profil. Andere können ein Foto '
              'dieses QR-Codes hochladen, um dich als Stellvertreter hinzuzufügen.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Stellvertreter-Regelung aktiv'),
          subtitle: const Text(
            'Hinterlegte Stellvertreter dürfen meine Termin- und Kursbuchungen stornieren.',
          ),
          value: overview.deputiesEnabled,
          onChanged: _busy ? null : _toggleEnabled,
        ),
        const Divider(),
        Text('Meine Stellvertreter', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _addByPhoto,
              icon: const Icon(Icons.photo_camera_outlined, size: 18),
              label: const Text('Foto des Barcodes hochladen'),
            ),
            TextButton.icon(
              onPressed: _busy ? null : _addByCode,
              icon: const Icon(Icons.keyboard_outlined, size: 18),
              label: const Text('Code eingeben'),
            ),
          ],
        ),
        if (overview.deputies.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Noch keine Stellvertreter hinterlegt.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final deputy in overview.deputies)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.how_to_reg_outlined),
              title: Text(deputy.displayName),
              subtitle: Text(
                [
                  deputy.scopeLabel,
                  if (deputy.barcodeCode != null) deputy.barcodeCode!,
                ].join(' · '),
              ),
              trailing: IconButton(
                tooltip: 'Stellvertreter entfernen',
                onPressed: _busy ? null : () => _removeDeputy(deputy),
                icon: const Icon(Icons.delete_outline),
              ),
            ),
        const Divider(),
        Text('Ich bin Stellvertreter für', style: theme.textTheme.titleSmall),
        const SizedBox(height: 4),
        if (overview.represented.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(
              'Du bist derzeit für niemanden als Stellvertreter hinterlegt.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final person in overview.represented)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.people_outline),
              title: Text(person.displayName),
              subtitle: Text(
                '${person.scopeLabel} · '
                '${person.enabled ? 'Regelung aktiv' : 'Regelung deaktiviert'}',
              ),
            ),
        if (hasBookings) ...[
          const Divider(),
          Text('Stornierbare Buchungen', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          for (final booking in overview.eventBookings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(booking.eventTitle),
              subtitle: Text(
                [
                  'Termin für ${booking.representedName}',
                  if (booking.startTime != null) Fmt.date(booking.startTime!),
                ].join(' · '),
              ),
              trailing: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => _cancelRepresented(
                          title: booking.eventTitle,
                          representedName: booking.representedName,
                          cancel: () => context
                              .read<DeputyService>()
                              .cancelRepresentedEvent(
                                '${booking.representedUserId}',
                                booking.eventId,
                              ),
                        ),
                icon: const Icon(Icons.event_busy, size: 18),
                label: const Text('Stornieren'),
              ),
            ),
          for (final booking in overview.courseBookings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.school_outlined),
              title: Text(booking.courseName),
              subtitle: Text('Kurs für ${booking.representedName}'),
              trailing: TextButton.icon(
                onPressed: _busy
                    ? null
                    : () => _cancelRepresented(
                          title: booking.courseName,
                          representedName: booking.representedName,
                          cancel: () => context
                              .read<DeputyService>()
                              .cancelRepresentedCourse(
                                '${booking.representedUserId}',
                                booking.courseId,
                              ),
                        ),
                icon: const Icon(Icons.cancel_outlined, size: 18),
                label: const Text('Stornieren'),
              ),
            ),
        ],
      ],
    );
  }
}

class _DeputyRequest {
  const _DeputyRequest({this.code, this.eventId});

  final String? code;
  final String? eventId;
}

class _AddDeputyDialog extends StatefulWidget {
  const _AddDeputyDialog({this.file});

  /// Bereits ausgewähltes Foto; null = Eingabe per Klartext-Code.
  final PickedFile? file;

  @override
  State<_AddDeputyDialog> createState() => _AddDeputyDialogState();
}

class _AddDeputyDialogState extends State<_AddDeputyDialog> {
  final _codeCtrl = TextEditingController();
  late Future<List<CourseEvent>> _eventsFuture;
  String? _eventId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _eventsFuture =
        context.read<EventService>().fetchEvents(upcoming: true, limit: 100);
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final file = widget.file;
    return AlertDialog(
      title: const Text('Stellvertreter hinzufügen'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (file != null)
                Text(
                  'Barcode-Foto: ${file.name}',
                  style: theme.textTheme.bodySmall,
                )
              else
                TextField(
                  controller: _codeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Barcode-Code',
                    hintText: 'z. B. BDP-A1B2-C3D4',
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
              const SizedBox(height: 12),
              FutureBuilder<List<CourseEvent>>(
                future: _eventsFuture,
                builder: (context, snapshot) {
                  final events = snapshot.data ?? const <CourseEvent>[];
                  return DropdownButtonFormField<String>(
                    initialValue: _eventId ?? '',
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Gültigkeit',
                      helperText: 'Alle Termine oder nur ein bestimmter Termin',
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('Alle Termine'),
                      ),
                      for (final event in events)
                        DropdownMenuItem<String>(
                          value: event.id,
                          child: Text(
                            event.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _eventId = (value == null || value.isEmpty) ? null : value;
                    }),
                  );
                },
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        FilledButton(
          onPressed: () {
            if (file == null && _codeCtrl.text.trim().isEmpty) {
              setState(() => _error = 'Bitte den Barcode-Code eingeben.');
              return;
            }
            Navigator.of(context).pop(_DeputyRequest(
              code: file == null ? _codeCtrl.text.trim() : null,
              eventId: _eventId,
            ));
          },
          child: const Text('Hinzufügen'),
        ),
      ],
    );
  }
}
