import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';

class TreeView extends StatefulWidget {
  const TreeView({super.key});

  @override
  State<TreeView> createState() => _TreeViewState();
}

class _TreeViewState extends State<TreeView> {
  final _searchController = TextEditingController();
  late Future<List<KnowledgeNode>> _future;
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

  Future<List<KnowledgeNode>> _load() {
    final service = context.read<TreeService>();
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      _isSearch = false;
      return service.fetchRoots();
    }
    _isSearch = true;
    return service.search(query);
  }

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wissensbaum'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _reload(),
              onChanged: (value) {
                if (value.isEmpty) _reload();
              },
              decoration: InputDecoration(
                hintText: 'Im Wissensbaum suchen …',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Suche löschen',
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _reload();
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: AsyncView<List<KnowledgeNode>>(
              future: _future,
              onRetry: _reload,
              builder: (context, nodes) {
                if (nodes.isEmpty) {
                  return EmptyState(
                    icon: Icons.account_tree_outlined,
                    title: _isSearch ? 'Nichts gefunden' : 'Wissensbaum ist leer',
                    message: _isSearch
                        ? 'Versuche es mit einem anderen Suchbegriff.'
                        : 'Es wurden noch keine Wissensknoten angelegt.',
                  );
                }
                return ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    if (!_isSearch)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.lightbulb_outline, color: theme.colorScheme.primary),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Wähle einen Bereich und tauche Schritt für Schritt tiefer in das Thema ein.',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_isSearch)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                        child: Text(
                          '${nodes.length} Treffer',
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
