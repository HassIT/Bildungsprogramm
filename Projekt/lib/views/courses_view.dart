import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

class CoursesView extends StatefulWidget {
  const CoursesView({super.key});

  @override
  State<CoursesView> createState() => _CoursesViewState();
}

class _CoursesViewState extends State<CoursesView> {
  final _searchController = TextEditingController();
  String? _status;
  late Future<List<Course>> _future;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _future = _load();
  }

  void _onSearchChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Course>> _load() {
    return context.read<CourseService>().fetchCourses(
          query: _searchController.text,
          status: _status,
        );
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
        title: Text(l10n.navCourses),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await showCourseEditor(context);
          if (saved == true) _reload();
        },
        icon: Icon(Icons.add),
        label: Text(l10n.t_neuer_kurs),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _reload(),
              decoration: InputDecoration(
                hintText: l10n.t_kurse_durchsuchen,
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
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterChip(
                  label: l10n.home_showAll,
                  selected: _status == null,
                  onSelected: () {
                    setState(() {
      _status = null;
    });
                    _reload();
                  },
                ),
                for (final entry in {
                  'geplant': l10n.statusPlanned,
                  'geschlossen': l10n.statusClosed,
                  'abgesagt': l10n.statusCancelled,
                }.entries)
                  _FilterChip(
                    label: entry.value,
                    selected: _status == entry.key,
                    onSelected: () {
                      setState(() {
      _status = entry.key;
    });
                      _reload();
                    },
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncView<List<Course>>(
              future: _future,
              onRetry: _reload,
              builder: (context, courses) {
                if (courses.isEmpty) {
                  return EmptyState(
                    icon: Icons.school_outlined,
                    title: l10n.t_keine_kurse_gefunden,
                    message: l10n.t_passe_den_suchbegriff_oder_den_status_an,
                  );
                }
                return ListView.builder(
                  padding: EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return CourseCard(
                      course: course,
                      onTap: () => context.push('/courses/${course.id}'),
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
