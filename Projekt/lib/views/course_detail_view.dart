import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';

class CourseDetailView extends StatefulWidget {
  const CourseDetailView({super.key, required this.courseId});

  final String courseId;

  @override
  State<CourseDetailView> createState() => _CourseDetailViewState();
}

class _CourseDetailViewState extends State<CourseDetailView> {
  late Future<Course> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Course> _load() => context.read<CourseService>().fetchCourse(widget.courseId);

  void _reload() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kurs'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<Course>(
        future: _future,
        onRetry: _reload,
        builder: (context, course) => ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            _CourseHeader(course: course),
            SectionHeader(
              title: 'Termine',
              subtitle: course.events.isEmpty
                  ? 'Noch keine Termine geplant'
                  : '${course.events.length} Termine',
            ),
            if (course.events.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Für diesen Kurs sind aktuell keine Veranstaltungen hinterlegt.'),
              )
            else
              ...course.events.map((event) => EventCard(event: event)),
            SectionHeader(
              title: 'Materialien',
              subtitle: '${course.materials.length} Dateien und Links',
            ),
            if (course.materials.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('Für diesen Kurs sind noch keine Materialien hinterlegt.'),
              )
            else
              ...course.materials.map((material) => _MaterialTile(material: material)),
          ],
        ),
      ),
    );
  }
}

class _CourseHeader extends StatelessWidget {
  const _CourseHeader({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final feedback = course.feedback;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      course.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip(status: course.status),
                ],
              ),
              if (course.description != null) ...[
                const SizedBox(height: 12),
                Text(course.description!, style: theme.textTheme.bodyLarge),
              ],
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InfoChip(icon: Icons.category_outlined, label: Fmt.capitalize(course.category)),
                  InfoChip(icon: Icons.groups_outlined, label: 'max. ${course.maxParticipants}'),
                  if (course.minAge > 0 || course.maxAge < 100)
                    InfoChip(
                      icon: Icons.cake_outlined,
                      label: '${course.minAge}–${course.maxAge} Jahre',
                    ),
                  InfoChip(
                    icon: Icons.people_outline,
                    label: Fmt.capitalize(course.targetGroup),
                  ),
                  if (feedback != null && feedback.count > 0)
                    InfoChip(
                      icon: Icons.star_outline,
                      label: '${Fmt.rating(feedback.averageRating)} · ${feedback.count} Bewertungen',
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MaterialTile extends StatefulWidget {
  const _MaterialTile({required this.material});

  final LearningMaterial material;

  @override
  State<_MaterialTile> createState() => _MaterialTileState();
}

class _MaterialTileState extends State<_MaterialTile> {
  bool _expanded = false;
  Future<LearningMaterial>? _future;

  LearningMaterial get material => widget.material;

  IconData get _icon {
    switch (material.materialType) {
      case 'video':
        return Icons.play_circle_outline;
      case 'audio':
        return Icons.audiotrack_outlined;
      case 'bild':
        return Icons.image_outlined;
      case 'link':
        return Icons.link;
      case 'präsentation':
        return Icons.slideshow_outlined;
      default:
        return Icons.description_outlined;
    }
  }

  void _toggle() {
    if (_expanded) {
      setState(() => _expanded = false);
      return;
    }
    if (!material.hasContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Für dieses Material ist noch kein Inhalt hinterlegt.'),
        ),
      );
      return;
    }
    setState(() {
      _expanded = true;
      _future = context.read<CourseService>().fetchMaterial(material.id);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        alignment: 0.1,
      );
    });
  }

  void _reload() {
    setState(() {
      _future = context.read<CourseService>().fetchMaterial(material.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Icon(_icon),
            title: Text(material.title),
            subtitle: material.description == null
                ? Text(Fmt.capitalize(material.materialType))
                : Text(
                    material.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
            onTap: _toggle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  Fmt.capitalize(material.materialType),
                  style: theme.textTheme.labelSmall,
                ),
                const SizedBox(width: 8),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            AsyncView<LearningMaterial>(
              future: _future!,
              onRetry: _reload,
              loading: const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
              builder: (context, detail) => ContentPanel(
                title: detail.title,
                description: detail.description,
                sectionTitle: 'Inhalt',
                onClose: _toggle,
                meta: [
                  if (detail.courseName != null)
                    InfoChip(
                      icon: Icons.school_outlined,
                      label: detail.courseName!,
                    ),
                  InfoChip(
                    icon: _icon,
                    label: Fmt.capitalize(detail.materialType),
                  ),
                ],
                child: StructuredContent(detail.content ?? ''),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
