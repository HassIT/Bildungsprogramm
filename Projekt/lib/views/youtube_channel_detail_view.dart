import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/async_view.dart' show EmptyState;
import '../widgets/youtube_embed.dart';

/// Detailansicht eines importierten YouTube-Kanals mit den Videos.
class YouTubeChannelDetail extends StatefulWidget {
  const YouTubeChannelDetail({super.key, required this.channelId});

  final int channelId;

  @override
  State<YouTubeChannelDetail> createState() => _YouTubeChannelDetailState();
}

class _YouTubeChannelDetailState extends State<YouTubeChannelDetail> {
  YouTubeChannelDetailData? _detail;
  bool _loading = true;
  String? _error;
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  Future<void> _loadDetail({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final detail = await context
          .read<YouTubeChannelService>()
          .fetchChannelDetail(widget.channelId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
        _loading = false;
        _error = null;
      });
      _schedulePolling(detail.channel);
    } catch (e) {
      if (!mounted) return;
      if (silent) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _schedulePolling(YouTubeChannel channel) {
    _poller?.cancel();
    if (channel.isDone || channel.isFailed) return;
    _poller = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      _loadDetail(silent: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: _detail == null
            ? const Text('Kanal-Details')
            : Text(_detail!.channel.kanalName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: () => _loadDetail(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
                      const SizedBox(height: 16),
                      Text('Fehler: $_error', textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      FilledButton(onPressed: () => _loadDetail(), child: const Text('Erneut laden')),
                    ],
                  ),
                )
              : _detail == null
                  ? const Center(child: Text('Kanal nicht gefunden'))
                  : _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final channel = _detail!.channel;
    final videos = _detail!.videos;
    final assigned = videos.where((video) => video.isAssigned).length;
    final review = videos.where((video) => video.isReview).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _channelAvatar(channel),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              channel.kanalName,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (channel.kanalBeschreibung != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  channel.kanalBeschreibung!,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _Stat(icon: Icons.videocam, label: '${channel.videoCount} Videos'),
                      _Stat(icon: Icons.account_tree, label: '$assigned im Wissensbaum'),
                      _Stat(icon: Icons.help_outline, label: '$review zur Prüfung'),
                      _Stat(icon: Icons.schedule, label: _statusLabel(channel)),
                    ],
                  ),
                  if (!channel.isDone) ...[
                    const SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: channel.fortschritt / 100,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        channel.nachricht ?? 'Import läuft …',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  if (channel.isFailed && channel.fehler != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      channel.fehler!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Videos',
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (videos.isEmpty)
            EmptyState(
              icon: Icons.video_library_outlined,
              title: 'Noch keine Videos',
              message: channel.isDone
                  ? 'Für diesen Kanal wurden keine Videos gefunden.'
                  : 'Der Import läuft noch.',
            )
          else
            ...videos.map((video) => _VideoTile(video: video)),
        ],
      ),
    );
  }

  Widget _channelAvatar(YouTubeChannel channel) {
    if (channel.kanalBanner != null && channel.kanalBanner!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Image.network(
          channel.kanalBanner!,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackAvatar(),
        ),
      );
    }
    return _fallbackAvatar();
  }

  Widget _fallbackAvatar() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(
        Icons.person,
        color: Theme.of(context).colorScheme.onSecondaryContainer,
      ),
    );
  }

  String _statusLabel(YouTubeChannel channel) {
    switch (channel.status) {
      case 'importing':
        return 'Importiert ${channel.fortschritt}%';
      case 'analysing':
        return 'Analyse ${channel.fortschritt}%';
      case 'done':
        return 'Fertig';
      case 'failed':
        return 'Fehler';
      case 'pending':
        return 'In der Warteschlange';
      default:
        return 'Ausstehend';
    }
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

/// Einzelnes Video aus einem Kanal – aufklappbar mit eingebettetem Player.
class _VideoTile extends StatefulWidget {
  const _VideoTile({required this.video});

  final YouTubeChannelVideo video;

  @override
  State<_VideoTile> createState() => _VideoTileState();
}

class _VideoTileState extends State<_VideoTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final video = widget.video;
    final thumbnail = video.thumbnailUrl ??
        'https://img.youtube.com/vi/${video.videoId}/hqdefault.jpg';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: video.videoId.isEmpty
                ? null
                : () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          thumbnail,
                          width: 168,
                          height: 95,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 168,
                            height: 95,
                            color: theme.colorScheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.videocam,
                              size: 40,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      if (video.dauer != null)
                        Positioned(
                          right: 4,
                          bottom: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              video.dauer!,
                              style: const TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          ),
                        ),
                      if (video.videoId.isNotEmpty)
                        Container(
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            _expanded ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          video.titel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _metaLine(video),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _assignmentChip(context, video),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded && video.videoId.isNotEmpty)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: YoutubeEmbed(videoId: video.videoId),
            ),
        ],
      ),
    );
  }

  String _metaLine(YouTubeChannelVideo video) {
    final parts = <String>[];
    if (video.veroeffentlicht != null) {
      final date = video.veroeffentlicht!;
      parts.add(
        '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.${date.year}',
      );
    }
    if (video.aufrufe != null) {
      parts.add('${_formatNumber(video.aufrufe!)} Aufrufe');
    }
    return parts.join(' · ');
  }

  String _formatNumber(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      if (i > 0 && (text.length - i) % 3 == 0) buffer.write('.');
      buffer.write(text[i]);
    }
    return buffer.toString();
  }

  Widget _assignmentChip(BuildContext context, YouTubeChannelVideo video) {
    final theme = Theme.of(context);

    if (video.isAssigned) {
      final label = video.assignedTreeTitel ?? 'Knoten #${video.assignedTreeId}';
      final confidence = video.konfidenzProzent;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ActionChip(
            avatar: Icon(Icons.account_tree, size: 16, color: theme.colorScheme.tertiary),
            label: Text(confidence == null ? label : '$label · $confidence %'),
            onPressed: video.assignedTreeId == null
                ? null
                : () => context.push('/tree/${video.assignedTreeId}'),
            visualDensity: VisualDensity.compact,
          ),
          if (video.zugeordnetesFach != null) ...[
            const SizedBox(width: 8),
            Text(
              video.zugeordnetesFach!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      );
    }

    if (video.isReview) {
      final proposal = video.vorgeschlagenerTreeTitel ??
          (video.assignedTreeTitel ??
              (video.vorgeschlagenerTreeId == null
                  ? null
                  : 'Knoten #${video.vorgeschlagenerTreeId}'));
      final confidence = video.konfidenzProzent;
      return Chip(
        avatar: Icon(Icons.help_outline, size: 16, color: theme.colorScheme.error),
        label: Text(
          [
            'Zur Prüfung',
            if (proposal != null) 'Vorschlag: $proposal',
            if (confidence != null) '$confidence %',
          ].join(' · '),
        ),
        visualDensity: VisualDensity.compact,
        backgroundColor: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
      );
    }

    return Chip(
      avatar: const Icon(Icons.hourglass_empty, size: 16),
      label: Text(video.isPending ? 'Wartet auf Analyse' : 'Nicht zugeordnet'),
      visualDensity: VisualDensity.compact,
    );
  }
}
