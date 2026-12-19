import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

/// Lerngruppen: eigene Gruppen anlegen und Mitglieder per Barcode/E-Mail verwalten.
class GroupsView extends StatefulWidget {
  const GroupsView({super.key});

  @override
  State<GroupsView> createState() => _GroupsViewState();
}

class _GroupsViewState extends State<GroupsView> {
  late Future<List<LearningGroup>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<LearningGroup>> _load() => context.read<GroupService>().fetchGroups();

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _createGroup() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _GroupEditorDialog(),
    );
    if (created == true && mounted) _reload();
  }

  Future<void> _openGroup(LearningGroup group) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _GroupDetailDialog(groupId: group.id),
    );
    if (changed == true && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navGroups),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.t_neue_lerngruppe,
            onPressed: _createGroup,
            icon: Icon(Icons.group_add_outlined),
          ),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<List<LearningGroup>>(
        future: _future,
        onRetry: _reload,
        builder: (context, groups) {
          if (groups.isEmpty) {
            return EmptyState(
              icon: Icons.groups_outlined,
              title: l10n.t_noch_keine_lerngruppen,
              message: l10n.t_lege_eine_lerngruppe_an_und_fuge_mitglieder_p,
              action: FilledButton.icon(
                onPressed: _createGroup,
                icon: Icon(Icons.group_add_outlined),
                label: Text(l10n.t_lerngruppe_anlegen),
              ),
            );
          }
          return ListView.builder(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 32),
            itemCount: groups.length,
            itemBuilder: (context, index) {
              final group = groups[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: EdgeInsets.fromLTRB(16, 10, 12, 10),
                  leading: CircleAvatar(
                    child: Icon(
                      group.isOwner ? Icons.star_outline : Icons.groups_outlined,
                    ),
                  ),
                  title: Text(
                    group.name,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (group.description != null &&
                          group.description!.trim().isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Text(group.description!),
                        ),
                      SizedBox(height: 4),
                      Text(
                        '${l10n.groups_memberCount('${group.memberCount}')}'
                        '${group.isOwner ? l10n.groups_managedByYou : ''}',
                      ),
                    ],
                  ),
                  trailing: Icon(Icons.chevron_right),
                  onTap: () => _openGroup(group),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _GroupEditorDialog extends StatefulWidget {
  const _GroupEditorDialog({this.initial});

  final LearningGroup? initial;

  @override
  State<_GroupEditorDialog> createState() => _GroupEditorDialogState();
}

class _GroupEditorDialogState extends State<_GroupEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name ?? '');
    _description = TextEditingController(text: widget.initial?.description ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final service = context.read<GroupService>();
      final initial = widget.initial;
      if (initial == null) {
        await service.createGroup(
          name: _name.text.trim(),
          description: _description.text.trim(),
        );
      } else {
        await service.updateGroup(
          initial.id,
          name: _name.text.trim(),
          description: _description.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = l10n.t_speichern_fehlgeschlagen('${e}');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return EditorDialogShell(
      title: widget.initial == null ? l10n.t_lerngruppe_anlegen : l10n.t_lerngruppe_bearbeiten,
      formKey: _formKey,
      saving: _saving,
      error: _error,
      onSave: _save,
      children: [
        TextFormField(
          controller: _name,
          autofocus: true,
          decoration: InputDecoration(labelText: l10n.schoolYears_nameLabel),
          validator: (value) =>
              value == null || value.trim().isEmpty ? l10n.schoolYears_nameRequired : null,
        ),
        TextFormField(
          controller: _description,
          maxLines: 2,
          decoration: InputDecoration(labelText: l10n.t_beschreibung_optional),
        ),
      ],
    );
  }
}

class _GroupDetailDialog extends StatefulWidget {
  const _GroupDetailDialog({required this.groupId});

  final String groupId;

  @override
  State<_GroupDetailDialog> createState() => _GroupDetailDialogState();
}

class _GroupDetailDialogState extends State<_GroupDetailDialog> {
  late Future<LearningGroup> _future;
  final _memberInput = TextEditingController();
  bool _busy = false;
  bool _changed = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _memberInput.dispose();
    super.dispose();
  }

  Future<LearningGroup> _load() =>
      context.read<GroupService>().fetchGroup(widget.groupId);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _addMember() async {
    final raw = _memberInput.text.trim();
    if (raw.isEmpty || _busy) return;
    final isEmail = raw.contains('@');
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<GroupService>().addMember(
            widget.groupId,
            code: isEmail ? null : raw,
            email: isEmail ? raw : null,
          );
      if (!mounted) return;
      _memberInput.clear();
      _changed = true;
      setState(() {
      _busy = false;
    });
      _reload();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.t_mitglied_konnte_nicht_hinzugefugt_werden('${e}');
      });
    }
  }

  Future<void> _removeMember(LearningGroupMember member) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<GroupService>().removeMember(widget.groupId, member.userId);
      if (!mounted) return;
      setState(() {
      _busy = false;
    });
      _changed = true;
      _reload();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = l10n.t_mitglied_konnte_nicht_entfernt_werden('${e}');
      });
    }
  }

  Future<void> _editGroup(LearningGroup group) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _GroupEditorDialog(initial: group),
    );
    if (saved == true && mounted) {
      _changed = true;
      _reload();
    }
  }

  Future<void> _deleteGroup(LearningGroup group) async {
    final ok = await confirmDelete(context, group.name);
    if (!ok || !mounted) return;
    try {
      await context.read<GroupService>().deleteGroup(group.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
      _error = l10n.t_loschen_fehlgeschlagen('${e}');
    });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Dialog(
      insetPadding: EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 620,
          maxHeight: size.height * 0.88,
        ),
        child: FutureBuilder<LearningGroup>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.groups_loadError('${snapshot.error ?? ''}')),
                    SizedBox(height: 12),
                    FilledButton(onPressed: _reload, child: Text(l10n.retry)),
                  ],
                ),
              );
            }
            final group = snapshot.data!;
            final canRemoveOthers = group.isOwner;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 16, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              group.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (group.description != null &&
                                group.description!.trim().isNotEmpty)
                              Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  group.description!,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (canRemoveOthers)
                        IconButton(
                          tooltip: l10n.t_lerngruppe_bearbeiten,
                          onPressed: () => _editGroup(group),
                          icon: Icon(Icons.edit_outlined),
                        ),
                      if (canRemoveOthers)
                        IconButton(
                          tooltip: l10n.t_lerngruppe_loschen,
                          onPressed: () => _deleteGroup(group),
                          icon: Icon(Icons.delete_outline),
                        ),
                      IconButton(
                        tooltip: l10n.close,
                        onPressed: () => Navigator.of(context).pop(_changed),
                        icon: Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1),
                if (group.isOwner)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _memberInput,
                            enabled: !_busy,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _addMember(),
                            decoration: InputDecoration(
                              labelText: l10n.t_mitglied_hinzufugen,
                              hintText: l10n.t_barcode_code_oder_e_mail,
                              prefixIcon: Icon(Icons.person_add_alt_outlined),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _busy ? null : _addMember,
                          icon: Icon(Icons.add),
                          label: Text(l10n.add),
                        ),
                      ],
                    ),
                  ),
                if (_error != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: EditorErrorBox(message: _error!),
                  ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Text(
                    l10n.t_mitglieder('${group.members.length}'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.fromLTRB(8, 0, 8, 12),
                    children: [
                      for (final member in group.members)
                        ListTile(
                          leading: CircleAvatar(
                            child: Icon(
                              member.isOwner ? Icons.star_outline : Icons.person_outline,
                            ),
                          ),
                          title: Text(member.displayName),
                          subtitle: Text([
                            if (member.email != null) member.email!,
                            if (member.barcodeCode != null) member.barcodeCode!,
                          ].join(' · ')),
                          trailing: member.isOwner
                              ? Tooltip(
                                  message: l10n.t_gruppenersteller,
                                  child: Icon(Icons.star, size: 20),
                                )
                              : (canRemoveOthers
                                  ? IconButton(
                                      tooltip: l10n.t_mitglied_entfernen,
                                      onPressed: _busy ? null : () => _removeMember(member),
                                      icon: Icon(Icons.person_remove_outlined),
                                    )
                                  : null),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
