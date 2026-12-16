import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class TreeDetailView extends StatefulWidget {
  const TreeDetailView({super.key, required this.nodeId});

  final int nodeId;

  @override
  State<TreeDetailView> createState() => _TreeDetailViewState();
}

class _TreeDetailViewState extends State<TreeDetailView> {
  late Future<KnowledgeNode> _future;
  bool? _understoodOverride;
  bool _savingUnderstood = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<KnowledgeNode> _load() =>
      context.read<TreeService>().fetchNode(widget.nodeId);

  void _reload() {
    setState(() {
      _understoodOverride = null;
      _future = _load();
    });
  }

  Future<void> _setUnderstood(KnowledgeNode node, bool understood) async {
    if (_savingUnderstood) return;
    setState(() => _savingUnderstood = true);
    try {
      final result =
          await context.read<TreeService>().setUnderstood(node.id, understood);
      if (!mounted) return;
      setState(() => _understoodOverride = result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result
                ? '„${node.titel}“ als kapiert markiert.'
                : 'Markierung für „${node.titel}“ entfernt.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Markierung konnte nicht gespeichert werden: $e')),
      );
    } finally {
      if (mounted) setState(() => _savingUnderstood = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wissensknoten'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<KnowledgeNode>(
        future: _future,
        onRetry: _reload,
        builder: (context, node) {
          final understood = _understoodOverride ?? node.understood;
          return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            if (node.ancestors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final ancestor in node.ancestors)
                      ActionChip(
                        label: Text(ancestor.titel),
                        onPressed: () => context.push('/tree/${ancestor.id}'),
                      ),
                    Chip(
                      label: Text(node.titel),
                      backgroundColor:
                          Theme.of(context).colorScheme.secondaryContainer,
                    ),
                  ],
                ),
              ),
            _NodeHeader(
              node: node,
              understood: understood,
              busy: _savingUnderstood,
              onToggleUnderstood: (value) => _setUnderstood(node, value),
            ),
            if (node.children.isNotEmpty)
              SectionHeader(
                title: 'Unterthemen',
                subtitle: '${node.children.length} Einträge',
              ),
            ...node.children.map(
              (child) => TreeNodeCard(
                node: child,
                onTap: () => context.push('/tree/${child.id}'),
              ),
            ),
            if (node.videos.isNotEmpty)
              SectionHeader(
                title: 'Lehrvideos',
                subtitle: '${node.videos.length} Empfehlungen',
              ),
            ...node.videos.map((video) => VideoTile(video: video)),
            if (node.notes.isNotEmpty)
              SectionHeader(
                title: 'Community-Notizen',
                subtitle: '${node.notes.length} Beiträge',
              ),
            ...node.notes.map((note) => NoteCard(note: note)),
            if (node.children.isEmpty && node.videos.isEmpty && node.notes.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Für diesen Knoten sind noch keine Inhalte hinterlegt.'),
              ),
          ],
        );
        },
      ),
    );
  }
}

class _NodeHeader extends StatelessWidget {
  const _NodeHeader({
    required this.node,
    required this.understood,
    required this.busy,
    required this.onToggleUnderstood,
  });

  final KnowledgeNode node;
  final bool understood;
  final bool busy;
  final ValueChanged<bool> onToggleUnderstood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mime = node.mime;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${node.id}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      node.titel,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(status: node.status),
                ],
              ),
              if (node.beschreibung != null) ...[
                const SizedBox(height: 14),
                Text(node.beschreibung!, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (node.schwierigkeit != null)
                    InfoChip(
                      icon: Icons.signal_cellular_alt,
                      label: Fmt.statusLabel(node.schwierigkeit!),
                    ),
                  if (node.lernzeitMin != null)
                    InfoChip(
                      icon: Icons.schedule,
                      label: Fmt.duration(node.lernzeitMin),
                    ),
                  InfoChip(
                    icon: Icons.layers_outlined,
                    label: 'Detailgrad ${node.detailgrad}',
                  ),
                  if (mime != null)
                    InfoChip(
                      icon: Icons.attach_file,
                      label: '${mime.medienkategorie} (${mime.dateiendung})',
                    ),
                  if (node.videoCount > 0)
                    InfoChip(icon: Icons.play_circle_outline, label: '${node.videoCount} Videos'),
                  if (node.noteCount > 0)
                    InfoChip(icon: Icons.forum_outlined, label: '${node.noteCount} Notizen'),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: busy ? null : () => onToggleUnderstood(!understood),
                    style: understood
                        ? null
                        : FilledButton.styleFrom(
                            backgroundColor: theme.colorScheme.secondaryContainer,
                            foregroundColor: theme.colorScheme.onSecondaryContainer,
                          ),
                    icon: Icon(
                      understood
                          ? Icons.check_circle
                          : Icons.check_circle_outline,
                      size: 20,
                    ),
                    label: Text(
                      understood ? 'Kapiert' : 'Als kapiert markieren',
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (node.viewCount > 0)
                    Expanded(
                      child: Text(
                        '${node.viewCount}-mal angesehen',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
              if (node.voraussetzungId != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      'Voraussetzung:',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      label: Text('Knoten ${node.voraussetzungId}'),
                      onPressed: () => context.push('/tree/${node.voraussetzungId}'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
