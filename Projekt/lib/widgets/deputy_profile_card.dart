import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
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
  String _deputyScopeLabel(Deputy deputy) {
    if (!deputy.isEventScoped) return l10n.r_alle_termine;
    final title = deputy.eventTitle;
    return title == null
        ? l10n.deputyScope_onlyEvent
        : l10n.deputyScope_onlyEventNamed(title);
  }

  String _representedScopeLabel(RepresentedPerson person) {
    if (person.scope != 'event' || person.eventId == null) {
      return l10n.r_alle_termine;
    }
    final title = person.eventTitle;
    return title == null
        ? l10n.deputyScope_onlyEvent
        : l10n.deputyScope_onlyEventNamed(title);
  }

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
        _error = context.l10n.deputyProfile_loadError('$e');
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
          ? context.l10n.deputyProfile_enabledSnack
          : context.l10n.deputyProfile_disabledSnack);
    } catch (e) {
      _snack(context.l10n.deputyProfile_saveError('$e'));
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
      _snack(context.l10n.deputyProfile_imageSelectError('$e'));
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
      _snack(context.l10n.deputyProfile_addedSnack('${deputy.displayName}', _deputyScopeLabel(deputy)));
    } catch (e) {
      _snack(context.l10n.deputyProfile_addError('$e'));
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
      _snack(context.l10n.deputyProfile_addedSnack('${deputy.displayName}', _deputyScopeLabel(deputy)));
    } catch (e) {
      _snack(context.l10n.deputyProfile_addError('$e'));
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
      _snack(context.l10n.deputyProfile_removedSnack('${deputy.displayName}'));
    } catch (e) {
      _snack(context.l10n.deputyProfile_removeError('$e'));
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
        title: Text(l10n.r_buchung_stornieren),
        content: Text(
          l10n.r_soll_fur_als_stellvertreter_storniert_werden('${title}', '${representedName}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.t_stornieren),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _busy = true);
    try {
      await cancel();
      await _load(silent: true);
      _snack(l10n.r_buchung_fur_wurde_storniert('${representedName}'));
    } catch (e) {
      _snack(l10n.t_stornierung_fehlgeschlagen('${e}'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.qr_code_2, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.r_mein_barcode_stellvertreter,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  tooltip: l10n.refresh,
                  onPressed: _loading || _busy ? null : _load,
                  icon: Icon(Icons.refresh, size: 20),
                ),
              ],
            ),
            SizedBox(height: 4),
            if (_loading)
              Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_error!),
                  SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _load,
                    icon: Icon(Icons.refresh),
                    label: Text(l10n.retry),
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
              padding: EdgeInsets.all(10),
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
          SizedBox(height: 8),
          Center(
            child: SelectableText(
              overview.barcodeCode,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          SizedBox(height: 4),
          Center(
            child: Text(
              l10n.r_dieser_code_ist_eindeutig_fur_dein_profil_and,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          SizedBox(height: 8),
          Divider(),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.r_stellvertreter_regelung_aktiv),
          subtitle: Text(
            l10n.r_hinterlegte_stellvertreter_durfen_meine_termi,
          ),
          value: overview.deputiesEnabled,
          onChanged: _busy ? null : _toggleEnabled,
        ),
        Divider(),
        Text(l10n.r_meine_stellvertreter, style: theme.textTheme.titleSmall),
        SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            OutlinedButton.icon(
              onPressed: _busy ? null : _addByPhoto,
              icon: Icon(Icons.photo_camera_outlined, size: 18),
              label: Text(l10n.r_foto_des_barcodes_hochladen),
            ),
            TextButton.icon(
              onPressed: _busy ? null : _addByCode,
              icon: Icon(Icons.keyboard_outlined, size: 18),
              label: Text(l10n.r_code_eingeben),
            ),
          ],
        ),
        if (overview.deputies.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
              l10n.r_noch_keine_stellvertreter_hinterlegt,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final deputy in overview.deputies)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.how_to_reg_outlined),
              title: Text(deputy.displayName),
              subtitle: Text(
                [
                  _deputyScopeLabel(deputy),
                  if (deputy.barcodeCode != null) deputy.barcodeCode!,
                ].join(' · '),
              ),
              trailing: IconButton(
                tooltip: l10n.r_stellvertreter_entfernen,
                onPressed: _busy ? null : () => _removeDeputy(deputy),
                icon: Icon(Icons.delete_outline),
              ),
            ),
        Divider(),
        Text(l10n.r_ich_bin_stellvertreter_fur, style: theme.textTheme.titleSmall),
        SizedBox(height: 4),
        if (overview.represented.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text(
              l10n.r_du_bist_derzeit_fur_niemanden_als_stellvertre,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final person in overview.represented)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.people_outline),
              title: Text(person.displayName),
              subtitle: Text(
                '${_representedScopeLabel(person)} · '
                '${person.enabled ? l10n.deputyProfile_ruleActive : l10n.deputyProfile_ruleInactive}',
              ),
            ),
        if (hasBookings) ...[
          Divider(),
          Text(l10n.r_stornierbare_buchungen, style: theme.textTheme.titleSmall),
          SizedBox(height: 4),
          for (final booking in overview.eventBookings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.event_outlined),
              title: Text(booking.eventTitle),
              subtitle: Text(
                [
                  l10n.r_termin_fur('${booking.representedName}'),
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
                icon: Icon(Icons.event_busy, size: 18),
                label: Text(l10n.t_stornieren),
              ),
            ),
          for (final booking in overview.courseBookings)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.school_outlined),
              title: Text(booking.courseName),
              subtitle: Text(l10n.r_kurs_fur('${booking.representedName}')),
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
                icon: Icon(Icons.cancel_outlined, size: 18),
                label: Text(l10n.t_stornieren),
              ),
            ),
        ],
      ],
    );
  }
}

class _DeputyRequest {
  _DeputyRequest({this.code, this.eventId});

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
      title: Text(l10n.r_stellvertreter_hinzufugen),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (file != null)
                Text(
                  l10n.r_barcode_foto('${file.name}'),
                  style: theme.textTheme.bodySmall,
                )
              else
                TextField(
                  controller: _codeCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.r_barcode_code,
                    hintText: l10n.r_z_b_bdp_a1b2_c3d4,
                  ),
                  textCapitalization: TextCapitalization.characters,
                ),
              SizedBox(height: 12),
              FutureBuilder<List<CourseEvent>>(
                future: _eventsFuture,
                builder: (context, snapshot) {
                  final events = snapshot.data ?? <CourseEvent>[];
                  return DropdownButtonFormField<String>(
                    initialValue: _eventId ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.r_gultigkeit,
                      helperText: l10n.r_alle_termine_oder_nur_ein_bestimmter_termin,
                    ),
                    items: [
                      DropdownMenuItem<String>(
                        value: '',
                        child: Text(l10n.r_alle_termine),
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
                SizedBox(height: 10),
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
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (file == null && _codeCtrl.text.trim().isEmpty) {
              setState(() => _error = l10n.r_bitte_den_barcode_code_eingeben);
              return;
            }
            Navigator.of(context).pop(_DeputyRequest(
              code: file == null ? _codeCtrl.text.trim() : null,
              eventId: _eventId,
            ));
          },
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
