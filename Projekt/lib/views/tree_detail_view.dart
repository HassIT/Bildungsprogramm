import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_provider.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../utils/video_language.dart';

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
                ? l10n.t_als_kapiert_markiert('${node.titel}')
                : l10n.t_markierung_fur_entfernt('${node.titel}'),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.t_markierung_konnte_nicht_gespeichert_werden('${e}'))),
      );
    } finally {
      if (mounted) setState(() => _savingUnderstood = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languages = context.watch<AuthProvider>().user?.verstandeneSprachen ??
        const ['de'];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.home_statsTreeNodes),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<KnowledgeNode>(
        future: _future,
        onRetry: _reload,
        builder: (context, node) {
          if (!contentMatchesAnyLanguageList(
              node.sprache, node.sprachen, languages)) {
            return EmptyState(
              icon: Icons.account_tree_outlined,
              title: l10n.tree_noneInLanguage,
              message: l10n.tree_noneInLanguageMessage,
            );
          }
          final understood = _understoodOverride ?? node.understood;
          final ancestors = node.ancestors
              .where((ancestor) => contentMatchesAnyLanguageList(
                  'de', ancestor.sprachen, languages))
              .toList(growable: false);
          final children = node.children
              .where((child) => contentMatchesAnyLanguageList(
                  child.sprache, child.sprachen, languages))
              .toList(growable: false);
          final videos = node.videos
              .where((video) => contentMatchesAnyLanguageList(
                  video.sprache, video.sprachen, languages))
              .toList(growable: false);
          return ListView(
          padding: EdgeInsets.only(bottom: 32),
          children: [
            if (ancestors.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final ancestor in ancestors)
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
            if (children.isNotEmpty)
              SectionHeader(
                title: l10n.t_unterthemen,
                subtitle: l10n.t_eintrage('${children.length}'),
              ),
            ...children.map(
              (child) => TreeNodeCard(
                node: child,
                onTap: () => context.push('/tree/${child.id}'),
              ),
            ),
            if (children.isEmpty && node.children.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  l10n.tree_noneInLanguage,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            if (videos.isNotEmpty)
              SectionHeader(
                title: l10n.home_statsVideos,
                subtitle: l10n.t_empfehlungen('${videos.length}'),
              ),
            ...videos.map((video) => VideoTile(video: video)),
            if (videos.isEmpty && node.videos.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  l10n.videos_noneInLanguage,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            if (node.notes.isNotEmpty)
              SectionHeader(
                title: l10n.t_community_notizen,
                subtitle: l10n.t_beitrage('${node.notes.length}'),
              ),
            ...node.notes.map((note) => NoteCard(note: note)),
            if (children.isEmpty && videos.isEmpty && node.notes.isEmpty)
              Padding(
                padding: EdgeInsets.all(24),
                child: Text(l10n.t_fur_diesen_knoten_sind_noch_keine_inhalte_hinterlegt),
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
      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(20),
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
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      node.titel,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  StatusChip(status: node.status),
                ],
              ),
              if (node.beschreibung != null) ...[
                SizedBox(height: 14),
                Text(node.beschreibung!, style: theme.textTheme.bodyLarge),
              ],
              SizedBox(height: 16),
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
                    label: l10n.t_detailgrad('${node.detailgrad}'),
                  ),
                  if (mime != null)
                    InfoChip(
                      icon: Icons.attach_file,
                      label: '${mime.medienkategorie} (${mime.dateiendung})',
                    ),
                  if (node.videoCount > 0)
                    InfoChip(icon: Icons.play_circle_outline, label: l10n.treeNodeCard_videos('${node.videoCount}')),
                  if (node.noteCount > 0)
                    InfoChip(icon: Icons.forum_outlined, label: l10n.treeNodeCard_notes('${node.noteCount}')),
                ],
              ),
              SizedBox(height: 16),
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
                      understood ? l10n.challenge_understood : l10n.t_als_kapiert_markieren,
                    ),
                  ),
                  SizedBox(width: 12),
                  if (node.viewCount > 0)
                    Expanded(
                      child: Text(
                        l10n.t_mal_angesehen('${node.viewCount}'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
              if (node.voraussetzungId != null) ...[
                SizedBox(height: 16),
                Row(
                  children: [
                    Text(
                      l10n.t_voraussetzung,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(width: 8),
                    ActionChip(
                      label: Text(l10n.t_knoten('${node.voraussetzungId}')),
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
