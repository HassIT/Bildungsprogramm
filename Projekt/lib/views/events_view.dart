import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_service.dart';
import '../services/services.dart';
import '../services/storage.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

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
    setState(() {
      _locating = true;
    });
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
            : (lat != null && lng != null ? l10n.t_aktuelle_position : null);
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
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t_veranstaltungen),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: isCurrentUserAdmin(context)
          ? FloatingActionButton.extended(
              onPressed: () async {
                final saved = await showEventEditor(context);
                if (saved == true) _reload();
              },
              icon: Icon(Icons.add),
              label: Text(l10n.t_neuer_termin),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.t_kommende),
                    icon: Icon(Icons.upcoming_outlined),
                  ),
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.home_showAll),
                    icon: Icon(Icons.event_note_outlined),
                  ),
                ],
                selected: {_upcomingOnly},
                onSelectionChanged: (selection) {
                  setState(() {
      _upcomingOnly = selection.first;
    });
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
                        ? l10n.t_keine_termine_im_umkreis_von_km('${_radiusKm!.round()}')
                        : (_upcomingOnly ? l10n.t_keine_kommenden_termine : l10n.t_noch_keine_termine),
                    message: radiusActive
                        ? l10n.t_erweitere_den_suchradius_oder_wahle_alle_entfernungen
                        : (_upcomingOnly
                            ? l10n.t_sobald_neue_veranstaltungen_geplant_sind_ersc
                            : l10n.t_es_wurden_noch_keine_veranstaltungen_angelegt),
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
                        padding: EdgeInsets.only(top: 4, bottom: 24),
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
      padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.my_location_outlined, size: 16, color: theme.colorScheme.primary),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  _locating
                      ? l10n.t_standort_wird_ermittelt
                      : (_hasLocation
                          ? l10n.events_location(
                              _locationLabel ?? l10n.events_currentPosition,
                            )
                          : l10n.t_kein_standort_verfugbar_radiusfilter_nicht_aktiv),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!_locating)
                IconButton(
                  tooltip: l10n.t_standort_neu_ermitteln,
                  visualDensity: VisualDensity.compact,
                  onPressed: _initLocation,
                  icon: Icon(Icons.refresh, size: 18),
                ),
            ],
          ),
          SizedBox(height: 2),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _radiusOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final option = _radiusOptions[index];
                final label =
                    option == null ? l10n.t_alle_entfernungen : l10n.t_km('${option.round()}');
                final enabled = option == null || _hasLocation;
                return ChoiceChip(
                  label: Text(label),
                  selected: _radiusKm == option,
                  onSelected: enabled
                      ? (_) {
                          setState(() {
      _radiusKm = option;
    });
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
