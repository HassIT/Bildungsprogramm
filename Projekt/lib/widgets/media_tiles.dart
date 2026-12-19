import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import 'async_view.dart';
import 'content_panel.dart';
import 'inline_video_player.dart';
import 'status_chip.dart';
import 'structured_content.dart';
import 'youtube_embed.dart';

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
    final l = context.l10n;
    final video = widget.video;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _VideoThumbnail(video: video),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.titel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          video.kanal,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _videoSubtitle(video, l),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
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
                final transcript = detail.transkript?.trim() ?? '';
                final isDetailYouTube = _isYouTubeVideo(detail);
                return ContentPanel(
                  title: detail.titel,
                  description: detail.beschreibung,
                  onClose: _toggle,
                  meta: [
                    if (detail.kanal.isNotEmpty)
                      InfoChip(icon: Icons.person_outline, label: detail.kanal),
                    if (detail.dauer != null)
                      InfoChip(icon: Icons.schedule, label: detail.dauer!),
                    if (detail.aufrufe != null)
                      InfoChip(
                        icon: Icons.visibility_outlined,
                        label: l.mediaTiles_views('${Fmt.number(detail.aufrufe)}'),
                      ),
                    if (detail.veroeffentlicht != null)
                      InfoChip(
                        icon: Icons.calendar_today_outlined,
                        label: Fmt.date(detail.veroeffentlicht),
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
                      if (isDetailYouTube)
                        _YouTubeWatch(video: detail)
                      else if (detail.url.isNotEmpty) ...[
                        InlineVideoPlayer(url: detail.url, title: detail.titel),
                        const SizedBox(height: 20),
                      ],
                      if (transcript.isNotEmpty) ...[
                        Text(
                          l.mediaTiles_transcript,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        StructuredContent(transcript),
                      ],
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

bool _isYouTube(String url) {
  final lower = url.toLowerCase();
  return lower.contains('youtube.com') || lower.contains('youtu.be');
}

final _youTubeIdPattern = RegExp(r'^[A-Za-z0-9_-]{11}$');

/// Erkennt echte YouTube-Videos auch dann, wenn die gespeicherte URL (z. B.
/// durch ältere Seed-Migrationen) auf einen lokalen Lernclip zeigt. Als
/// zusätzlicher Beleg dient das YouTube-Thumbnail, damit kurze Seed-IDs
/// nicht fälschlich als YouTube-Video gelten.
bool _isYouTubeVideo(YoutubeVideo video) {
  if (_isYouTube(video.url)) return true;
  final id = video.videoId.trim();
  if (!_youTubeIdPattern.hasMatch(id)) return false;
  final thumb = (video.thumbnailUrl ?? '').toLowerCase();
  return thumb.contains('ytimg.com') || thumb.contains('youtube.com');
}

String _videoSubtitle(YoutubeVideo video, AppLocalizations l) {
  final parts = <String>[
    if (video.aufrufe != null) l.mediaTiles_views('${Fmt.number(video.aufrufe)}'),
    if (video.veroeffentlicht != null) Fmt.date(video.veroeffentlicht),
  ];
  if (parts.isNotEmpty) return parts.join(' · ');
  return [
    if (video.kanal.isNotEmpty) video.kanal,
    if (video.dauer != null) video.dauer!,
    if (video.sprache.isNotEmpty) video.sprache.toUpperCase(),
  ].join(' · ');
}

class _VideoThumbnail extends StatelessWidget {
  const _VideoThumbnail({required this.video});

  final YoutubeVideo video;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const width = 168.0;
    const height = 94.0;
    final url = video.thumbnailUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url != null && url.isNotEmpty)
              Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stack) =>
                    _thumbnailFallback(theme),
              )
            else
              _thumbnailFallback(theme),
            Positioned(
              right: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  video.dauer ?? '',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _thumbnailFallback(ThemeData theme) {
    return Container(
      color: theme.colorScheme.errorContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.play_circle_outline,
        size: 36,
        color: theme.colorScheme.onErrorContainer,
      ),
    );
  }
}

class _YouTubeWatch extends StatelessWidget {
  const _YouTubeWatch({required this.video});

  final YoutubeVideo video;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ColoredBox(
                  color: Colors.black,
                  child: YoutubeEmbed(videoId: video.videoId),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l.mediaTiles_youtubeNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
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
