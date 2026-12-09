import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import 'async_view.dart';
import 'content_panel.dart';
import 'inline_video_player.dart';
import 'status_chip.dart';
import 'structured_content.dart';

class VideoTile extends StatefulWidget {
  const VideoTile({super.key, required this.video});

  final YoutubeVideo video;

  @override
  State<VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<VideoTile> {
  bool _expanded = false;
  Future<YoutubeVideo>? _future;

  void _toggle() {
    if (_expanded) {
      setState(() => _expanded = false);
      return;
    }
    setState(() {
      _expanded = true;
      _future = context.read<TreeService>().fetchVideo(widget.video.id);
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
      _future = context.read<TreeService>().fetchVideo(widget.video.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final video = widget.video;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            onTap: _toggle,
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
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            AsyncView<YoutubeVideo>(
              future: _future!,
              onRetry: _reload,
              loading: const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              ),
              builder: (context, detail) {
                final theme = Theme.of(context);
                return ContentPanel(
                  title: detail.titel,
                  description: detail.beschreibung,
                  onClose: _toggle,
                  meta: [
                    if (detail.kanal.isNotEmpty)
                      InfoChip(icon: Icons.person_outline, label: detail.kanal),
                    if (detail.dauer != null)
                      InfoChip(icon: Icons.schedule, label: detail.dauer!),
                    InfoChip(
                      icon: Icons.translate,
                      label: detail.sprache.toUpperCase(),
                    ),
                    if (detail.treeTitel != null)
                      InfoChip(icon: Icons.account_tree_outlined, label: detail.treeTitel!),
                    if (detail.schwierigkeit != null)
                      InfoChip(
                        icon: Icons.signal_cellular_alt,
                        label: Fmt.statusLabel(detail.schwierigkeit!),
                      ),
                  ],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (detail.url.isNotEmpty) ...[
                        InlineVideoPlayer(url: detail.url, title: detail.titel),
                        const SizedBox(height: 20),
                      ],
                      Text(
                        'Transkript',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      StructuredContent(detail.transkript ?? ''),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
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
