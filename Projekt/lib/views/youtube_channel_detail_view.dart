import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/async_view.dart' show EmptyState;
import '../widgets/youtube_embed.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';
import '../widgets/import_language_dialog.dart';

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
  bool _deleting = false;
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

  Future<void> _changeLanguage() async {
    final channel = _detail?.channel;
    if (channel == null) return;
    final language = await showImportLanguageDialog(
      context,
      currentLanguage: channel.sprache,
    );
    if (language == null || language == channel.sprache || !mounted) return;

    var updateVideos = true;
    if (channel.videoCount > 1) {
      final choice = await showUpdateAssignedEntriesDialog(
        context,
        count: channel.videoCount,
        language: language,
      );
      if (choice == null || !mounted) return;
      updateVideos = choice;
    }

    try {
      final updated = await context
          .read<YouTubeChannelService>()
          .updateChannelLanguage(
            channel.id,
            language,
            updateVideos: updateVideos,
          );
      if (!mounted) return;
      setState(() {
        _detail = YouTubeChannelDetailData(
          channel: updated,
          videos: _detail!.videos,
        );
      });
      await _loadDetail(silent: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.youtube_languageUpdated)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.youtube_languageUpdateFailed('$e'))),
      );
    }
  }

  Future<void> _changeVideoLanguage(YouTubeChannelVideo video) async {
    final language = await showImportLanguageDialog(
      context,
      currentLanguage: video.sprache,
    );
    if (language == null || language == video.sprache || !mounted) return;

    try {
      final updated = await context
          .read<YouTubeChannelService>()
          .updateVideoLanguage(widget.channelId, video.id, language);
      if (!mounted) return;
      setState(() {
        _detail = YouTubeChannelDetailData(
          channel: _detail!.channel,
          videos: _detail!.videos
              .map((entry) => entry.id == updated.id ? updated : entry)
              .toList(),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.youtube_languageUpdated)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.youtube_languageUpdateFailed('$e'))),
      );
    }
  }

  Future<void> _deleteChannel() async {
    final channel = _detail?.channel;
    if (channel == null || _deleting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeleteTitle),
        content: Text(l10n.confirmDeleteMessage(channel.kanalName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<YouTubeChannelService>().deleteChannel(channel.id);
      _poller?.cancel();
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.youtube_deleteSuccess)),
      );
      context.pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _deleting = false);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.youtube_deleteFailed('$e'))),
      );
    }
  }

  void _schedulePolling(YouTubeChannel channel) {
    _poller?.cancel();
    if (channel.isDone || channel.isFailed) return;
    _poller = Timer(Duration(seconds: 3), () {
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
            ? Text(l10n.t_kanal_details)
            : Text(_detail!.channel.kanalName),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_detail?.channel.canDelete == true)
            IconButton(
              tooltip: l10n.youtube_deleteChannel,
              onPressed: _deleting ? null : _deleteChannel,
              icon: _deleting
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      Icons.close,
                      color: Theme.of(context).colorScheme.error,
                    ),
            ),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: () => _loadDetail(),
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
                      SizedBox(height: 16),
                      Text(l10n.t_fehler('${_error}'), textAlign: TextAlign.center),
                      SizedBox(height: 16),
                      FilledButton(onPressed: () => _loadDetail(), child: Text(l10n.t_erneut_laden)),
                    ],
                  ),
                )
              : _detail == null
                  ? Center(child: Text(l10n.t_kanal_nicht_gefunden))
                  : _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    final channel = _detail!.channel;
    // Die Kanal-Detailansicht ist die Verwaltungsansicht des Imports:
    // Hier werden alle importierten Videos angezeigt, unabhängig von den
    // Profilsprachen, damit Sprachwechsel und Einzelbearbeitung sichtbar
    // und möglich bleiben.
    final videos = _detail!.videos;
    final assigned = videos.where((video) => video.isAssigned).length;
    final review = videos.where((video) => video.isReview).length;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _channelAvatar(channel),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                EditableLanguageFlag(
                                  code: channel.sprache,
                                  onTap: channel.canEdit && !_deleting
                                      ? _changeLanguage
                                      : null,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    channel.kanalName,
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (channel.kanalBeschreibung != null)
                              Padding(
                                padding: EdgeInsets.only(top: 6),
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
                  SizedBox(height: 14),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _Stat(icon: Icons.videocam, label: l10n.treeNodeCard_videos('${channel.videoCount}')),
                      _Stat(icon: Icons.account_tree, label: l10n.t_im_wissensbaum('${assigned}')),
                      _Stat(icon: Icons.help_outline, label: l10n.t_zur_prufung('${review}')),
                      _Stat(icon: Icons.schedule, label: _statusLabel(channel)),
                    ],
                  ),
                  if (!channel.isDone) ...[
                    SizedBox(height: 14),
                    LinearProgressIndicator(
                      value: channel.fortschritt / 100,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        channel.nachricht ?? l10n.t_import_lauft,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                  if (channel.isFailed && channel.fehler != null) ...[
                    SizedBox(height: 12),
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
          SizedBox(height: 20),
          Text(
            l10n.schoolYears_filterVideos,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          if (videos.isEmpty)
            EmptyState(
              icon: Icons.video_library_outlined,
              title: l10n.t_noch_keine_videos,
              message: channel.isDone
                  ? l10n.t_fur_diesen_kanal_wurden_keine_videos_gefunden
                  : l10n.t_der_import_lauft_noch,
            )
          else
            ...videos.map((video) => _VideoTile(
                  video: video,
                  onEditLanguage: channel.canEdit
                      ? () => _changeVideoLanguage(video)
                      : null,
                )),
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
        return l10n.t_importiert('${channel.fortschritt}');
      case 'analysing':
        return l10n.t_analyse('${channel.fortschritt}');
      case 'done':
        return l10n.t_fertig;
      case 'failed':
        return l10n.t_fehler_2;
      case 'pending':
        return l10n.t_in_der_warteschlange;
      default:
        return l10n.t_ausstehend;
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
        SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

/// Einzelnes Video aus einem Kanal – aufklappbar mit eingebettetem Player.
class _VideoTile extends StatefulWidget {
  const _VideoTile({required this.video, this.onEditLanguage});

  final YouTubeChannelVideo video;
  final VoidCallback? onEditLanguage;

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
      margin: EdgeInsets.only(bottom: 12),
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
              padding: EdgeInsets.all(12),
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
                            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              video.dauer!,
                              style: TextStyle(color: Colors.white, fontSize: 11),
                            ),
                          ),
                        ),
                      if (video.videoId.isNotEmpty)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          padding: EdgeInsets.all(8),
                          child: Icon(
                            _expanded ? Icons.pause : Icons.play_arrow,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 14),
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
                        SizedBox(height: 4),
                        Text(
                          _metaLine(video),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (video.sprachen.isNotEmpty || video.sprache.isNotEmpty) ...[
                          SizedBox(height: 4),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: [
                              EditableLanguageFlag(
                                code: video.sprache,
                                width: 18,
                                onTap: widget.onEditLanguage,
                              ),
                              for (final code in video.sprachen)
                                if (code != video.sprache)
                                  LanguageFlag(code: code, width: 18),
                            ],
                          ),
                        ],
                        SizedBox(height: 8),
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
      parts.add(l10n.mediaTiles_views('${_formatNumber(video.aufrufe!)}'));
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
      final label = video.assignedTreeTitel ?? l10n.t_knoten_2('${video.assignedTreeId}');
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
            SizedBox(width: 8),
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
                  : l10n.t_knoten_2('${video.vorgeschlagenerTreeId}')));
      final confidence = video.konfidenzProzent;
      return Chip(
        avatar: Icon(Icons.help_outline, size: 16, color: theme.colorScheme.error),
        label: Text(
          [
            l10n.t_zur_prufung_2,
            if (proposal != null) l10n.t_vorschlag('${proposal}'),
            if (confidence != null) '$confidence %',
          ].join(' · '),
        ),
        visualDensity: VisualDensity.compact,
        backgroundColor: theme.colorScheme.errorContainer.withValues(alpha: 0.5),
      );
    }

    return Chip(
      avatar: Icon(Icons.hourglass_empty, size: 16),
      label: Text(video.isPending ? l10n.t_wartet_auf_analyse : l10n.t_nicht_zugeordnet),
      visualDensity: VisualDensity.compact,
    );
  }
}
