import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/widgets.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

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
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.t_kurs),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _reload,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: AsyncView<Course>(
        future: _future,
        onRetry: _reload,
        builder: (context, course) => ListView(
          padding: EdgeInsets.only(bottom: 32),
          children: [
            _CourseHeader(course: course),
            if (canManageCourse(context, course))
              _CourseAdminBar(
                course: course,
                onChanged: _reload,
                onDeleted: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/courses');
                  }
                },
              ),
            // Anmeldung zum Kurs für alle angemeldeten Benutzer (auch Admins).
            _CourseBookingCard(course: course, onChanged: _reload),
            SectionHeader(
              title: l10n.t_termine,
              subtitle: course.events.isEmpty
                  ? l10n.t_noch_keine_termine_geplant
                  : l10n.courseCard_eventCount('${course.events.length}'),
            ),
            if (course.events.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(l10n.t_fur_diesen_kurs_sind_aktuell_keine_veranstalt),
              )
            else
              ...course.events.map(
                (event) => EventCard(
                  event: event,
                  onTap: () => context.push('/events/${event.id}'),
                ),
              ),
            SectionHeader(
              title: l10n.t_materialien,
              subtitle: l10n.t_dateien_und_links('${course.materials.length}'),
            ),
            if (course.materials.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(l10n.t_fur_diesen_kurs_sind_noch_keine_materialien_hinterlegt),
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
      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(20),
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
                  SizedBox(width: 12),
                  StatusChip(status: course.status),
                ],
              ),
              if (course.description != null) ...[
                SizedBox(height: 12),
                Text(course.description!, style: theme.textTheme.bodyLarge),
              ],
              SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InfoChip(
                    icon: Icons.category_outlined,
                    label: course.isCategoryPending
                        ? l10n.courseCard_categoryPending('${Fmt.capitalize(course.category)}')
                        : Fmt.capitalize(course.category),
                  ),
                  InfoChip(icon: Icons.groups_outlined, label: l10n.courseCard_maxParticipants('${course.maxParticipants}')),
                  if (course.minAge > 0 || course.maxAge < 100)
                    InfoChip(
                      icon: Icons.cake_outlined,
                      label: l10n.t_jahre('${course.minAge}', '${course.maxAge}'),
                    ),
                  InfoChip(
                    icon: Icons.people_outline,
                    label: Fmt.capitalize(course.targetGroup),
                  ),
                  if (feedback != null && feedback.count > 0)
                    InfoChip(
                      icon: Icons.star_outline,
                      label: l10n.t_bewertungen('${Fmt.rating(feedback.averageRating)}', '${feedback.count}'),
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

class _CourseAdminBar extends StatelessWidget {
  const _CourseAdminBar({
    required this.course,
    required this.onChanged,
    required this.onDeleted,
  });

  final Course course;
  final VoidCallback onChanged;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton.tonalIcon(
            onPressed: () async {
              final saved = await showCourseEditor(context, initial: course);
              if (saved == true) onChanged();
            },
            icon: Icon(Icons.edit_outlined),
            label: Text(l10n.t_pflegen),
          ),
          if (isCurrentUserAdmin(context))
            FilledButton.tonalIcon(
              onPressed: () async {
                final saved = await showEventEditor(context, presetCourseId: course.id);
                if (saved == true) onChanged();
              },
              icon: Icon(Icons.event_available_outlined),
              label: Text(l10n.t_neuer_termin),
            ),
          if (isCurrentUserAdmin(context) &&
              course.isCategoryPending &&
              course.categoryId != null)
            FilledButton.icon(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(l10n.t_kategorie_prufen),
                    content: Text(
                      l10n.t_kategorie_als_gepruft_markieren('${Fmt.capitalize(course.category)}'),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        child: Text(l10n.statusReviewed),
                      ),
                    ],
                  ),
                );
                if (ok != true || !context.mounted) return;
                try {
                  await context
                      .read<CourseService>()
                      .updateCategoryStatus(course.categoryId!, 'geprueft');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.t_kategorie_als_gepruft_markiert)),
                    );
                  }
                  onChanged();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.t_prufung_fehlgeschlagen('${e}'))),
                    );
                  }
                }
              },
              icon: Icon(Icons.pending_actions_outlined),
              label: Text(l10n.t_kategorie_prufen),
            ),
          OutlinedButton.icon(
            onPressed: () async {
              final service = context.read<CourseService>();
              final ok = await confirmDelete(context, course.name);
              if (!ok || !context.mounted) return;
              try {
                await service.delete(course.id);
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

class _CourseBookingCard extends StatefulWidget {
  const _CourseBookingCard({required this.course, required this.onChanged});

  final Course course;
  final VoidCallback onChanged;

  @override
  State<_CourseBookingCard> createState() => _CourseBookingCardState();
}

class _CourseBookingCardState extends State<_CourseBookingCard> {
  bool _busy = false;

  Future<void> _toggle() async {
    setState(() {
      _busy = true;
    });
    final service = context.read<BookingService>();
    final course = widget.course;
    try {
      if (course.bookedByMe) {
        await service.cancel(course.id);
      } else {
        await service.book(course.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(course.bookedByMe
                ? l10n.t_buchung_storniert
                : l10n.t_kurs_gebucht_viel_erfolg),
          ),
        );
        widget.onChanged();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.t_buchung_fehlgeschlagen('${e}'))));
      }
    } finally {
      if (mounted) setState(() {
      _busy = false;
    });
    }
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.event_available_outlined, color: theme.colorScheme.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    course.bookingCount == 1
                        ? l10n.courseDetail_bookingSingle('${course.bookingCount}')
                        : l10n.courseDetail_bookingPlural('${course.bookingCount}'),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (course.bookedByMe)
                  StatusChip(status: 'bestaetigt', compact: true),
              ],
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: course.bookedByMe
                  ? OutlinedButton.icon(
                      onPressed: _busy ? null : _toggle,
                      icon: _busy
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.event_busy_outlined),
                      label: Text(l10n.t_buchung_stornieren),
                    )
                  : FilledButton.icon(
                      onPressed: _busy || course.isClosed || course.isCancelled
                          ? null
                          : _toggle,
                      icon: _busy
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.event_available_outlined),
                      label: Text(
                        course.isCancelled
                            ? l10n.t_kurs_abgesagt
                            : course.isClosed
                                ? l10n.t_kurs_geschlossen
                                : l10n.t_kurs_buchen,
                      ),
                    ),
            ),
          ],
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
      setState(() {
      _expanded = false;
    });
      return;
    }
    if (!material.hasContent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.t_fur_dieses_material_ist_noch_kein_inhalt_hinterlegt),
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
        duration: Duration(milliseconds: 300),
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
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 5),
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
                SizedBox(width: 8),
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            Divider(height: 1),
            AsyncView<LearningMaterial>(
              future: _future!,
              onRetry: _reload,
              loading: Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
              builder: (context, detail) => ContentPanel(
                title: detail.title,
                description: detail.description,
                sectionTitle: l10n.t_inhalt,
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
