import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class EventsView extends StatefulWidget {
  const EventsView({super.key});

  @override
  State<EventsView> createState() => _EventsViewState();
}

class _EventsViewState extends State<EventsView> {
  bool _upcomingOnly = true;
  String? _selectedId;
  late Future<List<CourseEvent>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<CourseEvent>> _load() {
    return context.read<EventService>().fetchEvents(upcoming: _upcomingOnly);
  }

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
          Expanded(
            child: AsyncView<List<CourseEvent>>(
              future: _future,
              onRetry: _reload,
              builder: (context, events) {
                if (events.isEmpty) {
                  return EmptyState(
                    icon: Icons.event_busy_outlined,
                    title: _upcomingOnly ? 'Keine kommenden Termine' : 'Noch keine Termine',
                    message: _upcomingOnly
                        ? 'Sobald neue Veranstaltungen geplant sind, erscheinen sie hier.'
                        : 'Es wurden noch keine Veranstaltungen angelegt.',
                  );
                }
                final located = events.where((event) => event.hasCoordinates);
                return Column(
                  children: [
                    if (located.isNotEmpty)
                      EventMap(
                        events: events,
                        height: 220,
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
}
