import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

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
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t_person),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<Person>(
        future: _future,
        onRetry: _reload,
        builder: (context, person) => ListView(
          padding: EdgeInsets.only(bottom: 32),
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
                title: l10n.t_kinder,
                subtitle: l10n.t_eintrage('${person.children.length}'),
              ),
            ...person.children.map(
              (child) => _FamilyTile(member: child),
            ),
            if (person.parents.isNotEmpty)
              SectionHeader(
                title: l10n.t_eltern_erziehungsberechtigte,
                subtitle: l10n.t_eintrage('${person.parents.length}'),
              ),
            ...person.parents.map(
              (parent) => _FamilyTile(member: parent),
            ),
            SectionHeader(
              title: l10n.t_anmeldungen,
              subtitle: l10n.t_eintrage('${person.registrations.length}'),
            ),
            if (person.registrations.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(l10n.t_diese_person_hat_sich_noch_fur_keine_veransta),
              )
            else
              ...person.registrations.map(
                (registration) => Card(
                  margin: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                  child: ListTile(
                    leading: Icon(Icons.event_available_outlined),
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
      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          FilledButton.tonalIcon(
            onPressed: () async {
              final saved = await showPersonEditor(context, initial: person);
              if (saved == true) onChanged();
            },
            icon: Icon(Icons.edit_outlined),
            label: Text(l10n.t_pflegen),
          ),
          SizedBox(width: 8),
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
                      .showSnackBar(SnackBar(content: Text(l10n.t_loschen_fehlgeschlagen('${e}'))));
                }
              }
            },
            icon: Icon(Icons.delete_outline),
            label: Text(l10n.delete),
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
      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(20),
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
                  SizedBox(width: 16),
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
              SizedBox(height: 16),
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
                SizedBox(height: 12),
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
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        leading: Icon(Icons.family_restroom),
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
