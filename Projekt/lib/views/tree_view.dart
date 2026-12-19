import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_provider.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../utils/video_language.dart';

class TreeView extends StatefulWidget {
  const TreeView({super.key});

  @override
  State<TreeView> createState() => _TreeViewState();
}

class _TreeViewState extends State<TreeView> {
  final _searchController = TextEditingController();
  late Future<_TreeResults> _future;
  bool _isSearch = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<_TreeResults> _load() async {
    final service = context.read<TreeService>();
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      _isSearch = false;
      return _TreeResults(await service.fetchRoots(), []);
    }
    _isSearch = true;
    final nodes = await service.search(query);
    final videos = await service.searchVideos(query);
    return _TreeResults(nodes, videos);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languages = context.watch<AuthProvider>().user?.verstandeneSprachen ??
        const ['de'];
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.home_knowledgeTitle),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _reload(),
              onChanged: (value) {
                if (value.isEmpty) _reload();
              },
              decoration: InputDecoration(
                hintText: l10n.t_im_wissensbaum_suchen,
                prefixIcon: Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: l10n.t_suche_loschen,
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _reload();
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: AsyncView<_TreeResults>(
              future: _future,
              onRetry: _reload,
              builder: (context, results) {
                final nodes = results.nodes
                    .where((node) => contentMatchesAnyLanguageList(
                        node.sprache, node.sprachen, languages))
                    .toList(growable: false);
                final videos = results.videos
                    .where((video) => contentMatchesAnyLanguageList(
                        video.sprache, video.sprachen, languages))
                    .toList(growable: false);
                final filteredOut = results.nodes.isNotEmpty ||
                    results.videos.isNotEmpty;
                if (nodes.isEmpty && videos.isEmpty) {
                  return EmptyState(
                    icon: Icons.account_tree_outlined,
                    title: filteredOut
                        ? l10n.tree_noneInLanguage
                        : (_isSearch
                            ? l10n.t_nichts_gefunden
                            : l10n.t_wissensbaum_ist_leer),
                    message: filteredOut
                        ? l10n.tree_noneInLanguageMessage
                        : (_isSearch
                            ? l10n.t_versuche_es_mit_einem_anderen_suchbegriff
                            : l10n.t_es_wurden_noch_keine_wissensknoten_angelegt),
                  );
                }
                return ListView(
                  padding: EdgeInsets.only(bottom: 24),
                  children: [
                    if (!_isSearch)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.lightbulb_outline, color: theme.colorScheme.primary),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l10n.t_wahle_einen_bereich_und_tauche_schritt_fur_sc,
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_isSearch)
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: Text(
                          l10n.t_wissensknoten_videos('${nodes.length}', '${videos.length}'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ...nodes.map(
                      (node) => TreeNodeCard(
                        node: node,
                        onTap: () => context.push('/tree/${node.id}'),
                      ),
                    ),
                    if (videos.isNotEmpty) ...[
                      Padding(
                        padding: EdgeInsets.fromLTRB(20, 16, 20, 6),
                        child: Row(
                          children: [
                            Icon(
                              Icons.smart_display_outlined,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            SizedBox(width: 8),
                            Text(
                              l10n.t_videos('${videos.length}'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ...videos.map((video) => VideoTile(video: video)),
                    ],
                    if (_isSearch &&
                        videos.isEmpty &&
                        results.videos.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Text(
                          l10n.videos_noneInLanguage,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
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

/// Ergebnis einer Wissensbaum-Suche: Knoten und passende Videos.
class _TreeResults {
  _TreeResults(this.nodes, this.videos);

  final List<KnowledgeNode> nodes;
  final List<YoutubeVideo> videos;
}
