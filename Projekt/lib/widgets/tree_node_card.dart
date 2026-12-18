import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../utils/utils.dart';
import 'status_chip.dart';

class TreeNodeCard extends StatelessWidget {
  const TreeNodeCard({
    super.key,
    required this.node,
    this.onTap,
    this.showDescription = true,
  });

  final KnowledgeNode node;
  final VoidCallback? onTap;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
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
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${node.id}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      node.titel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusChip(status: node.status, compact: true),
                ],
              ),
              if (showDescription && node.beschreibung != null) ...[
                const SizedBox(height: 10),
                Text(
                  node.beschreibung!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 12),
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
                    InfoChip(icon: Icons.schedule, label: Fmt.duration(node.lernzeitMin)),
                  if (node.childCount > 0)
                    InfoChip(
                      icon: Icons.account_tree_outlined,
                      label: l.treeNodeCard_topics('${node.childCount}'),
                    ),
                  if (node.videoCount > 0)
                    InfoChip(
                      icon: Icons.play_circle_outline,
                      label: l.treeNodeCard_videos('${node.videoCount}'),
                    ),
                  if (node.noteCount > 0)
                    InfoChip(
                      icon: Icons.forum_outlined,
                      label: l.treeNodeCard_notes('${node.noteCount}'),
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
