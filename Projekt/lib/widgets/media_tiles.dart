import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/utils.dart';
import 'status_chip.dart';

class VideoTile extends StatelessWidget {
  const VideoTile({super.key, required this.video});

  final YoutubeVideo video;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        onTap: () => openExternalLink(
          context,
          video.url,
          fallbackQuery: [video.titel, video.kanal].where((e) => e.isNotEmpty).join(' '),
          emptyMessage: 'Für dieses Video ist kein Link hinterlegt.',
        ),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.errorContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.play_arrow_rounded,
            color: theme.colorScheme.onErrorContainer,
          ),
        ),
        title: Text(video.titel, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          [
            if (video.kanal.isNotEmpty) video.kanal,
            if (video.dauer != null) video.dauer!,
            if (video.sprache.isNotEmpty) video.sprache.toUpperCase(),
          ].join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (video.schwierigkeit != null)
              StatusChip(status: video.schwierigkeit!, compact: true),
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

class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note});

  final CommunityNote note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  note.verifiziert ? Icons.verified : Icons.forum_outlined,
                  size: 18,
                  color: note.verifiziert
                      ? Colors.green.shade600
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.autor,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                StatusChip(status: note.kategorie, compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Text(note.notizText, style: theme.textTheme.bodyMedium),
            if (note.erstelltAm != null) ...[
              const SizedBox(height: 6),
              Text(
                Fmt.date(note.erstelltAm),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
