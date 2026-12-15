import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/utils.dart';
import 'status_chip.dart';

class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course, this.onTap});

  final Course course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      course.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  StatusChip(status: course.status, compact: true),
                ],
              ),
              if (course.description != null) ...[
                const SizedBox(height: 8),
                Text(
                  course.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InfoChip(
                    icon: Icons.category_outlined,
                    label: course.isCategoryPending
                        ? '${Fmt.capitalize(course.category)} · zur Prüfung'
                        : Fmt.capitalize(course.category),
                  ),
                  InfoChip(icon: Icons.groups_outlined, label: 'max. ${course.maxParticipants}'),
                  if (course.minAge > 0 || course.maxAge < 100)
                    InfoChip(
                      icon: Icons.cake_outlined,
                      label: '${course.minAge}–${course.maxAge} J.',
                    ),
                  if (course.eventCount != null)
                    InfoChip(
                      icon: Icons.event_outlined,
                      label: '${course.eventCount} Termine',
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
