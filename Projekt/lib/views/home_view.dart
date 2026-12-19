import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/auth_provider.dart';
import '../services/services.dart';
import '../utils/video_language.dart';
import '../widgets/widgets.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

typedef _Dashboard = ({
  ProgrammeStats stats,
  List<CourseEvent> events,
  List<KnowledgeNode> roots,
});

class _HomeViewState extends State<HomeView> {
  late Future<_Dashboard> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Dashboard> _load() async {
    final statsService = context.read<StatsService>();
    final eventService = context.read<EventService>();
    final treeService = context.read<TreeService>();

    final results = await Future.wait<Object>([
      statsService.fetchStats(),
      eventService.fetchEvents(upcoming: true, limit: 4),
      treeService.fetchRoots(),
    ]);

    return (
      stats: results[0] as ProgrammeStats,
      events: results[1] as List<CourseEvent>,
      roots: results[2] as List<KnowledgeNode>,
    );
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l.refresh,
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<_Dashboard>(
        future: _future,
        onRetry: _reload,
        builder: (context, data) {
          final languages =
              context.watch<AuthProvider>().user?.verstandeneSprachen ??
                  const ['de'];
          final roots = data.roots
              .where((node) => contentMatchesAnyLanguageList(
                  node.sprache, node.sprachen, languages))
              .toList(growable: false);
          return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            const _HeroBanner(),
            _StatsGrid(stats: data.stats),
            SectionHeader(
              title: l.home_upcomingTitle,
              subtitle: l.home_upcomingSubtitle,
              action: TextButton(
                onPressed: () => context.go('/events'),
                child: Text(l.home_showAll),
              ),
            ),
            if (data.events.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _InlineEmpty(
                  icon: Icons.event_busy_outlined,
                  text: l.home_noUpcomingEvents,
                ),
              )
            else
              ...data.events.map(
                (event) => EventCard(
                  event: event,
                  onTap: () => context.push('/events/${event.id}'),
                ),
              ),
            SectionHeader(
              title: l.home_knowledgeTitle,
              subtitle: l.home_knowledgeSubtitle,
              action: TextButton(
                onPressed: () => context.go('/tree'),
                child: Text(l.home_explore),
              ),
            ),
            if (roots.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _InlineEmpty(
                  icon: Icons.account_tree_outlined,
                  text: l.home_treeEmpty,
                ),
              )
            else
              ...roots.map(
                (node) => TreeNodeCard(
                  node: node,
                  onTap: () => context.push('/tree/${node.id}'),
                ),
              ),
          ],
        );
        },
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: 16 / 8,
              child: Image.asset(
                'assets/images/1BildSagtMehrAls1000Worte.jpg',
                fit: BoxFit.cover,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.1),
                      Colors.black.withValues(alpha: 0.72),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.home_heroTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.home_heroSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats});

  final ProgrammeStats stats;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final cards = [
      (
        icon: Icons.school_outlined,
        value: '${stats.courses}',
        label: l.home_statsCourses,
        color: scheme.primary,
      ),
      (
        icon: Icons.event_available_outlined,
        value: '${stats.upcomingEvents}',
        label: l.home_statsUpcomingEvents,
        color: scheme.tertiary,
      ),
      (
        icon: Icons.account_tree_outlined,
        value: '${stats.treeNodes}',
        label: l.home_statsTreeNodes,
        color: scheme.secondary,
      ),
      (
        icon: Icons.play_circle_outline,
        value: '${stats.videos}',
        label: l.home_statsVideos,
        color: scheme.error,
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900
              ? 4
              : constraints.maxWidth >= 560
                  ? 3
                  : 2;
          const spacing = 12.0;
          final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final card in cards)
                SizedBox(
                  width: width,
                  height: 118,
                  child: StatCard(
                    icon: card.icon,
                    value: card.value,
                    label: card.label,
                    color: card.color,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _InlineEmpty extends StatelessWidget {
  const _InlineEmpty({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
