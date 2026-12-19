import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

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
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navPersons),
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
                final saved = await showPersonEditor(context);
                if (saved == true) _reload();
              },
              icon: Icon(Icons.add),
              label: Text(l10n.t_neue_person),
            )
          : null,
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final entry in {
                  null: l10n.home_showAll,
                  'eltern': l10n.personEditor_roleParents,
                  'kind': l10n.t_kinder,
                  'lehrer': l10n.personEditor_roleTeacher,
                  'organisator': l10n.t_organisatoren,
                }.entries)
                  Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(entry.value),
                      selected: _role == entry.key,
                      onSelected: (_) {
                        setState(() {
      _role = entry.key;
    });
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
                  return EmptyState(
                    icon: Icons.people_outline,
                    title: l10n.t_keine_personen_gefunden,
                    message: l10n.t_fur_diese_auswahl_liegen_keine_eintrage_vor,
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.only(top: 4, bottom: 24),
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
