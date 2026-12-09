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

class _MaterialTile extends StatelessWidget {
  const _MaterialTile({required this.material});

  final LearningMaterial material;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final link = material.contentUrl?.trim().isNotEmpty == true
        ? material.contentUrl
        : material.filePath?.trim().isNotEmpty == true
        ? material.filePath
        : null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        leading: Icon(_icon),
        title: Text(material.title),
        subtitle: material.description == null
            ? Text(Fmt.capitalize(material.materialType))
            : Text(
                material.description!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
        onTap: () => openExternalLink(
          context,
          link,
          emptyMessage:
              'Für dieses Material ist noch kein Link hinterlegt.',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Fmt.capitalize(material.materialType),
              style: theme.textTheme.labelSmall,
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.open_in_new,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
