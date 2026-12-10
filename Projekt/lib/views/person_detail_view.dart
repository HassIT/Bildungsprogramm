import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class PersonDetailView extends StatefulWidget {
  const PersonDetailView({super.key, required this.personId});

  final String personId;

  @override
  State<PersonDetailView> createState() => _PersonDetailViewState();
}

class _PersonDetailViewState extends State<PersonDetailView> {
  late Future<Person> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Person> _load() =>
      context.read<PersonService>().fetchPerson(widget.personId);

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Person'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<Person>(
        future: _future,
        onRetry: _reload,
        builder: (context, person) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _PersonHeader(person: person),
            if (isCurrentUserAdmin(context))
              _PersonAdminBar(
                person: person,
                onChanged: _reload,
                onDeleted: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/persons');
                  }
                },
              ),
            if (person.children.isNotEmpty)
              SectionHeader(
                title: 'Kinder',
                subtitle: '${person.children.length} Einträge',
              ),
            ...person.children.map(
              (child) => _FamilyTile(member: child),
            ),
            if (person.parents.isNotEmpty)
              SectionHeader(
                title: 'Eltern / Erziehungsberechtigte',
                subtitle: '${person.parents.length} Einträge',
              ),
            ...person.parents.map(
              (parent) => _FamilyTile(member: parent),
            ),
            SectionHeader(
              title: 'Anmeldungen',
              subtitle: '${person.registrations.length} Einträge',
            ),
            if (person.registrations.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Diese Person hat sich noch für keine Veranstaltung angemeldet.'),
              )
            else
              ...person.registrations.map(
                (registration) => Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  child: ListTile(
                    leading: const Icon(Icons.event_available_outlined),
                    title: Text(registration.eventTitle),
                    subtitle: Text(Fmt.dateTime(registration.startTime)),
                    trailing: StatusChip(status: registration.status, compact: true),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PersonAdminBar extends StatelessWidget {
  const _PersonAdminBar({
    required this.person,
    required this.onChanged,
    required this.onDeleted,
  });

  final Person person;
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
              final saved = await showPersonEditor(context, initial: person);
              if (saved == true) onChanged();
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Pflegen'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () async {
              final service = context.read<PersonService>();
              final ok = await confirmDelete(context, person.displayName);
              if (!ok || !context.mounted) return;
              try {
                await service.delete(person.id);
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

class _PersonHeader extends StatelessWidget {
  const _PersonHeader({required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Icon(
                      person.role == 'kind' ? Icons.child_care : Icons.person_outline,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      person.displayName,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  StatusChip(status: person.role),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (person.email != null)
                    InfoChip(icon: Icons.mail_outline, label: person.email!),
                  if (person.phone != null)
                    InfoChip(icon: Icons.phone_outlined, label: person.phone!),
                  if (person.dateOfBirth != null)
                    InfoChip(
                      icon: Icons.cake_outlined,
                      label: '${Fmt.date(person.dateOfBirth)} · ${Fmt.age(person.dateOfBirth)}',
                    ),
                ],
              ),
              if (person.notes != null) ...[
                const SizedBox(height: 12),
                Text(person.notes!, style: theme.textTheme.bodyMedium),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FamilyTile extends StatelessWidget {
  const _FamilyTile({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        leading: const Icon(Icons.family_restroom),
        title: Text(member.displayName),
        subtitle: Text(
          [
            if (member.relationshipType != null)
              Fmt.capitalize(member.relationshipType!),
            if (member.dateOfBirth != null) Fmt.age(member.dateOfBirth),
            if (member.email != null) member.email!,
          ].join(' · '),
        ),
        onTap: () => context.push('/persons/${member.id}'),
      ),
    );
  }
}
