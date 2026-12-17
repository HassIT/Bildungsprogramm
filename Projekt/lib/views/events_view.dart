import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/services.dart';
import '../services/storage.dart';
import '../widgets/widgets.dart';

class EventsView extends StatefulWidget {
  const EventsView({super.key});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  static const List<double?> _radiusOptions = [null, 10, 25, 50, 100, 250];

  bool _upcomingOnly = true;
  String? _selectedId;
  late Future<List<CourseEvent>> _future;

  bool _locating = true;
  double? _userLat;
  double? _userLng;
  String? _locationLabel;
  double? _radiusKm;

  bool get _hasLocation => _userLat != null && _userLng != null;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _initLocation();
  }

  Future<void> _initLocation() async {
    setState(() => _locating = true);
    try {
      final saved = await Storage.getDefaultAddress();
      final useSaved = await Storage.useDefaultAddress();
      final location = await AuthService.getPreferredLocation();
      if (!mounted) return;
      final lat = location?.$1;
      final lng = location?.$2;
      final usedSaved = saved != null &&
          (useSaved || (lat != null && lat == saved.latitude && lng == saved.longitude));
      setState(() {
        _userLat = lat;
        _userLng = lng;
        _locating = false;
        _locationLabel = usedSaved
            ? saved.address
            : (lat != null && lng != null ? 'Aktuelle Position' : null);
      });
      if (_radiusKm != null && lat != null && lng != null) _reload();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _userLat = null;
        _userLng = null;
        _locationLabel = null;
      });
    }
  }

  Future<List<CourseEvent>> _load() {
    final useRadius = _radiusKm != null && _hasLocation;
    return context.read<EventService>().fetchEvents(
          upcoming: _upcomingOnly,
          latitude: useRadius ? _userLat : null,
          longitude: useRadius ? _userLng : null,
          radiusKm: useRadius ? _radiusKm : null,
        );
  }

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Veranstaltungen'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: isCurrentUserAdmin(context)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await showEventEditor(context);
                if (saved == true) _reload();
              },
              icon: const Icon(Icons.add),
              label: const Text('Neuer Termin'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    label: Text('Kommende'),
                    icon: Icon(Icons.upcoming_outlined),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text('Alle'),
                    icon: Icon(Icons.event_note_outlined),
                  ),
                ],
                selected: {_upcomingOnly},
                onSelectionChanged: (selection) {
                  setState(() => _upcomingOnly = selection.first);
                  _reload();
                },
              ),
            ),
          ),
          _buildRadiusBar(theme),
          Expanded(
            child: AsyncView<List<CourseEvent>>(
              future: _future,
              onRetry: _reload,
              builder: (context, events) {
                if (events.isEmpty) {
                  final radiusActive = _radiusKm != null && _hasLocation;
                  return EmptyState(
                    icon: radiusActive
                        ? Icons.location_searching_outlined
                        : Icons.event_busy_outlined,
                    title: radiusActive
                        ? 'Keine Termine im Umkreis von ${_radiusKm!.round()} km'
                        : (_upcomingOnly ? 'Keine kommenden Termine' : 'Noch keine Termine'),
                    message: radiusActive
                        ? 'Erweitere den Suchradius oder wähle „Alle Entfernungen“.'
                        : (_upcomingOnly
                            ? 'Sobald neue Veranstaltungen geplant sind, erscheinen sie hier.'
                            : 'Es wurden noch keine Veranstaltungen angelegt.'),
                  );
                }
                final located = events.where((event) => event.hasCoordinates);
                return Column(
                  children: [
                    if (located.isNotEmpty)
                      EventMap(
                        events: events,
                        height: 200,
                        selectedId: _selectedId,
                        onEventSelected: (event) =>
                            setState(() => _selectedId = event.id),
                        onEventOpen: (event) =>
                            context.push('/events/${event.id}'),
                      ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 4, bottom: 24),
                        itemCount: events.length,
                        itemBuilder: (context, index) => EventCard(
                          event: events[index],
                          onTap: () => context.push('/events/${events[index].id}'),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRadiusBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.my_location_outlined, size: 16, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _locating
                      ? 'Standort wird ermittelt …'
                      : (_hasLocation
                          ? 'Standort: ${_locationLabel ?? 'Aktuelle Position'}'
                          : 'Kein Standort verfügbar – Radiusfilter nicht aktiv.'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!_locating)
                IconButton(
                  tooltip: 'Standort neu ermitteln',
                  visualDensity: VisualDensity.compact,
                  onPressed: _initLocation,
                  icon: const Icon(Icons.refresh, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _radiusOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final option = _radiusOptions[index];
                final label =
                    option == null ? 'Alle Entfernungen' : '${option.round()} km';
                final enabled = option == null || _hasLocation;
                return ChoiceChip(
                  label: Text(label),
                  selected: _radiusKm == option,
                  onSelected: enabled
                      ? (_) {
                          setState(() => _radiusKm = option);
                          _reload();
                        }
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
