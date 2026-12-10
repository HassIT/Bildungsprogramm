import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class PersonsView extends StatefulWidget {
  const PersonsView({super.key});

  @override
  State<PersonsView> createState() => _PersonsViewState();
}

class _PersonsViewState extends State<PersonsView> {
  String? _role;
  late Future<List<Person>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Person>> _load() {
    return context.read<PersonService>().fetchPersons(role: _role);
  }

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personen'),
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
                final saved = await showPersonEditor(context);
                if (saved == true) _reload();
              },
              icon: const Icon(Icons.add),
              label: const Text('Neue Person'),
            )
          : null,
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final entry in const {
                  null: 'Alle',
                  'eltern': 'Eltern',
                  'kind': 'Kinder',
                  'lehrer': 'Lehrer',
                  'organisator': 'Organisatoren',
                }.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(entry.value),
                      selected: _role == entry.key,
                      onSelected: (_) {
                        setState(() => _role = entry.key);
                        _reload();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<Person>>(
              future: _future,
              onRetry: _reload,
              builder: (context, persons) {
                if (persons.isEmpty) {
                  return const EmptyState(
                    icon: Icons.people_outline,
                    title: 'Keine Personen gefunden',
                    message: 'Für diese Auswahl liegen keine Einträge vor.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 24),
                  itemCount: persons.length,
                  itemBuilder: (context, index) {
                    final person = persons[index];
                    return PersonCard(
                      person: person,
                      onTap: () => context.push('/persons/${person.id}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
