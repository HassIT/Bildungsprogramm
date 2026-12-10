import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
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
            EventMap(
              events: [event],
              height: 260,
              zoom: 16,
              onEventOpen: null,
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
            const SectionHeader(
              title: 'Teilnahme',
              subtitle: 'Kapazität und Anmeldung',
            ),
            _ParticipationCard(event: event),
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
