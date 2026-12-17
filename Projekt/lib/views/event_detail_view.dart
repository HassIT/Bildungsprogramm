import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/document_preview_dialog.dart';
import '../widgets/widgets.dart';

class EventDetailView extends StatefulWidget {
  const EventDetailView({super.key, required this.eventId});

  final String eventId;

  @override
  State<EventDetailView> createState() => _EventDetailViewState();
}

class _EventDetailViewState extends State<EventDetailView> {
  late Future<CourseEvent> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<CourseEvent> _load() =>
      context.read<EventService>().fetchEvent(widget.eventId);

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Veranstaltung'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<CourseEvent>(
        future: _future,
        onRetry: _reload,
        builder: (context, event) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _EventHeader(event: event),
            if (event.thumbnailPath != null)
              _EventThumbnail(event: event),
            if (isCurrentUserAdmin(context))
              _EventAdminBar(
                event: event,
                onChanged: _reload,
                onDeleted: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/events');
                  }
                },
              ),
            SectionHeader(
              title: 'Standort',
              subtitle: event.hasCoordinates
                  ? 'Geolocation und Anfahrt'
                  : 'Adresse des Termins',
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth > 760
                    ? 760.0
                    : constraints.maxWidth;
                final height = (width / 1.8).clamp(240.0, 420.0).toDouble();
                return Center(
                  child: SizedBox(
                    width: width,
                    child: EventMap(
                      events: [event],
                      height: height,
                      zoom: 16,
                      onEventOpen: null,
                    ),
                  ),
                );
              },
            ),
            _LocationCard(event: event),
            if (event.description != null &&
                event.description!.trim().isNotEmpty) ...[
              const SectionHeader(
                title: 'Beschreibung',
                subtitle: 'Worum geht es?',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  event.description!,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.55,
                      ),
                ),
              ),
            ],
            if (event.documents.isNotEmpty) ...[
              SectionHeader(
                title: 'Dokumente',
                subtitle: '${event.documents.length} Dateien zum Inhalt',
              ),
              ...event.documents.map((document) => _DocumentCard(eventId: event.id, document: document)),
            ],
            const SectionHeader(
              title: 'Teilnahme',
              subtitle: 'Kapazität und Anmeldung',
            ),
            _ParticipationCard(event: event),
            _EventBookingCard(event: event, onChanged: _reload),
            if (event.courseId.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/courses/${event.courseId}'),
                  icon: const Icon(Icons.school_outlined),
                  label: const Text('Zum Kurs'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EventAdminBar extends StatelessWidget {
  const _EventAdminBar({
    required this.event,
    required this.onChanged,
    required this.onDeleted,
  });

  final CourseEvent event;
  final VoidCallback onChanged;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          FilledButton.tonalIcon(
            onPressed: () async {
              final saved = await showEventEditor(context, initial: event);
              if (saved == true) onChanged();
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Pflegen'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final service = context.read<EventService>();
              final ok = await confirmDelete(context, event.title);
              if (!ok || !context.mounted) return;
              try {
                await service.delete(event.id);
                onDeleted();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text('Löschen fehlgeschlagen: $e')));
                }
              }
            },
            icon: const Icon(Icons.delete_outline),
            label: const Text('Löschen'),
          ),
        ],
      ),
    );
  }
}

class _EventHeader extends StatelessWidget {
  const _EventHeader({required this.event});

  final CourseEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = event.startTime;
    final day = start == null ? '–' : Fmt.date(start);
    final timeRange = event.endTime == null
        ? Fmt.time(start)
        : '${Fmt.time(start)} – ${Fmt.time(event.endTime)}';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.event_outlined,
                size: 16,
                color: theme.colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 6),
              Text(
                '$day · $timeRange',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
              const Spacer(),
              StatusChip(status: event.status, compact: true),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            event.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (event.courseName != null) ...[
            const SizedBox(height: 6),
            Text(
              event.courseName!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
              ),
            ),
          ],
        ],
      ),
    );
  }
}


class _EventThumbnail extends StatelessWidget {
  const _EventThumbnail({required this.event});

  final CourseEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final url = context.read<EventService>().mediaUrl(event.thumbnailPath);
    if (url == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.eventId, required this.document});

  final String eventId;
  final EventDocument document;

  IconData get _icon {
    final name = (document.fileName ?? '').toLowerCase();
    final mime = (document.mimeType ?? '').toLowerCase();
    if (mime == 'application/pdf' || name.endsWith('.pdf')) {
      return Icons.picture_as_pdf_outlined;
    }
    if (mime.startsWith('image/') ||
        ['.jpg', '.jpeg', '.png', '.webp', '.gif'].any(name.endsWith)) {
      return Icons.image_outlined;
    }
    if (name.endsWith('.xls') || name.endsWith('.xlsx') || name.endsWith('.ods')) {
      return Icons.table_chart_outlined;
    }
    if (name.endsWith('.ppt') || name.endsWith('.pptx') || name.endsWith('.odp')) {
      return Icons.slideshow_outlined;
    }
    return Icons.description_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = [
      if (document.fileName != null) document.fileName!,
      if (document.formattedSize.isNotEmpty) document.formattedSize,
    ].join(' · ');

    void openPreview() => showDocumentPreviewDialog(
          context,
          eventId: eventId,
          document: document,
        );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        onTap: openPreview,
        leading: Icon(_icon, color: theme.colorScheme.primary),
        title: Text(document.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (document.description != null &&
                document.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(document.description!),
            ],
            if (details.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                details,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        trailing: IconButton(
          tooltip: 'Dokument ansehen',
          onPressed: openPreview,
          icon: const Icon(Icons.visibility_outlined),
        ),
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.event});

  final CourseEvent event;

  String? get _coordinates {
    if (!event.hasCoordinates) return null;
    final lat = event.latitude!;
    final lng = event.longitude!;
    final latLabel = '${lat.abs().toStringAsFixed(6)}° ${lat >= 0 ? 'N' : 'S'}';
    final lngLabel = '${lng.abs().toStringAsFixed(6)}° ${lng >= 0 ? 'O' : 'W'}';
    return '$latLabel, $lngLabel';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final location = event.location;
    final address = event.address;
    final coordinates = _coordinates;

    if (location == null && address == null && coordinates == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Text('Für diesen Termin ist kein Standort hinterlegt.'),
      );
    }

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (location != null)
              _Line(
                icon: Icons.meeting_room_outlined,
                title: location,
                subtitle: 'Raum / Treffpunkt',
              ),
            if (address != null)
              _Line(
                icon: Icons.map_outlined,
                title: address,
                subtitle: 'Adresse',
              ),
            if (coordinates != null)
              _Line(
                icon: Icons.my_location,
                title: coordinates,
                subtitle: 'Geolocation (Breite, Länge)',
              ),
            if (event.hasCoordinates && (location != null || address != null))
              const SizedBox(height: 2),
            if (event.hasCoordinates)
              Text(
                'Die Karte zeigt den hinterlegten Standort des Termins.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticipationCard extends StatelessWidget {
  const _ParticipationCard({required this.event});

  final CourseEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final start = event.startTime;
    final end = event.endTime;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Line(
              icon: Icons.schedule,
              title: '${Fmt.time(start)} – ${Fmt.time(end)}',
              subtitle: Fmt.date(start),
            ),
            _Line(
              icon: Icons.groups_outlined,
              title:
                  '${event.registeredCount} von ${event.maxParticipants} Plätzen belegt',
              subtitle: 'Teilnahme',
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: event.utilisation,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ein-Klick-Anmeldung für den angemeldeten Benutzer.
class _EventBookingCard extends StatefulWidget {
  const _EventBookingCard({required this.event, required this.onChanged});

  final CourseEvent event;
  final VoidCallback onChanged;

  @override
  State<_EventBookingCard> createState() => _EventBookingCardState();
}

class _EventBookingCardState extends State<_EventBookingCard> {
  EventBookingState? _state;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  bool get _bookable =>
      widget.event.isUpcoming &&
      widget.event.status != 'abgesagt' &&
      widget.event.status != 'abgeschlossen';

  Future<void> _loadStatus() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final state =
          await context.read<EventService>().fetchMyBooking(widget.event.id);
      if (!mounted) return;
      setState(() {
        _state = state;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _book() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final registration =
          await context.read<EventService>().bookEvent(widget.event.id);
      if (!mounted) return;
      final waitlisted = registration.status == 'warteliste';
      setState(() {
        _state = EventBookingState(
          eventId: widget.event.id,
          registered: true,
          status: registration.status,
          registrationId: registration.id,
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            waitlisted
                ? 'Termin ist ausgebucht – du stehst auf der Warteliste.'
                : 'Anmeldung erfolgreich – viel Spaß bei „${widget.event.title}“!',
          ),
        ),
      );
      widget.onChanged();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Anmeldung fehlgeschlagen: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await context.read<EventService>().cancelEventBooking(widget.event.id);
      if (!mounted) return;
      setState(() {
        _state = EventBookingState(eventId: widget.event.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anmeldung zurückgezogen.')),
      );
      widget.onChanged();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Abmeldung fehlgeschlagen: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _statusLabel(String? status) {
    switch (status) {
      case 'bestaetigt':
        return 'Bestätigt';
      case 'teilgenommen':
        return 'Teilgenommen';
      case 'warteliste':
        return 'Warteliste';
      default:
        return 'Angemeldet';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final registered = _state?.registered ?? false;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  registered
                      ? Icons.check_circle_outline
                      : Icons.event_available_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        registered ? 'Du bist angemeldet' : 'Noch nicht angemeldet',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        registered
                            ? 'Deine Anmeldung ist gespeichert.'
                            : _bookable
                                ? 'Mit einem Klick für diesen Termin anmelden.'
                                : 'Für diesen Termin ist keine Anmeldung möglich.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (registered && _state?.status != null)
                  StatusChip(status: _state!.status!, compact: true),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                'Status konnte nicht geladen werden: $_error',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: _loading
                  ? const OutlinedButton(
                      onPressed: null,
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : registered
                      ? OutlinedButton.icon(
                          onPressed: _busy ? null : _cancel,
                          icon: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.event_busy_outlined),
                          label: Text(
                            _state?.isWaitlisted == true
                                ? 'Von Warteliste abmelden'
                                : 'Anmeldung zurückziehen',
                          ),
                        )
                      : FilledButton.icon(
                          onPressed: _busy || !_bookable ? null : _book,
                          icon: _busy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.event_available_outlined),
                          label: Text(
                            !_bookable
                                ? 'Anmeldung nicht möglich'
                                : widget.event.registeredCount >=
                                            widget.event.maxParticipants &&
                                        widget.event.maxParticipants > 0
                                    ? 'Auf Warteliste setzen'
                                    : 'Jetzt anmelden',
                          ),
                        ),
            ),
            if (registered && _state?.status != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Status: ${_statusLabel(_state!.status)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
