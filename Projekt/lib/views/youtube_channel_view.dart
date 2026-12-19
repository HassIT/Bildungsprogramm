import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/auth_provider.dart';
import '../services/locale_provider.dart';
import '../services/services.dart';
import '../widgets/async_view.dart' show EmptyState;
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';
import '../widgets/import_language_dialog.dart';
import '../utils/video_language.dart';

/// YouTube-Kanal Ansicht: Kanal importieren, Import-Status verfolgen,
/// analysierte Videos ansehen.
class YouTubeChannelView extends StatefulWidget {
  const YouTubeChannelView({super.key});

  @override
  State<YouTubeChannelView> createState() => _YouTubeChannelViewState();
}

class _YouTubeChannelViewState extends State<YouTubeChannelView> {
  final _urlController = TextEditingController();
  final _focusNode = FocusNode();
  List<YouTubeChannel> _channels = [];
  final Set<int> _sessionChannelIds = <int>{};
  bool _loading = true;
  bool _submitting = false;
  String _importLanguage = 'de';
  String? _error;
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    _loadChannels();
  }

  @override
  void dispose() {
    _poller?.cancel();
    _urlController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _loadChannels({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final channels = await context.read<YouTubeChannelService>().fetchChannels();
      if (!mounted) return;
      setState(() {
        _channels = channels;
        _loading = false;
        _error = null;
      });
      _schedulePolling(channels);
    } catch (e) {
      if (!mounted) return;
      if (silent) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _schedulePolling(List<YouTubeChannel> channels) {
    _poller?.cancel();
    final active = channels.any(
      (channel) => !channel.isDone && !channel.isFailed,
    );
    if (!active) return;
    _poller = Timer(Duration(seconds: 3), () {
      if (!mounted) return;
      _loadChannels(silent: true);
    });
  }

  Future<void> _changeLanguage(YouTubeChannel channel) async {
    final language = await showImportLanguageDialog(
      context,
      currentLanguage: channel.sprache,
    );
    if (language == null || language == channel.sprache || !mounted) return;

    try {
      final updated = await context
          .read<YouTubeChannelService>()
          .updateChannelLanguage(channel.id, language);
      if (!mounted) return;
      setState(() {
        _channels = _channels
            .map((entry) => entry.id == updated.id ? updated : entry)
            .toList();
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

  Future<void> _deleteChannel(YouTubeChannel channel) async {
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

    try {
      await context.read<YouTubeChannelService>().deleteChannel(channel.id);
      if (!mounted) return;
      setState(() {
        _channels = _channels.where((entry) => entry.id != channel.id).toList();
        _sessionChannelIds.remove(channel.id);
      });
      _schedulePolling(_channels);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.youtube_deleteSuccess)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.youtube_deleteFailed('$e'))),
      );
    }
  }

  Future<void> _importChannel() async {
    final url = _urlController.text.trim();
    if (url.isEmpty || _submitting) return;

    setState(() => _submitting = true);
    try {
      final imported = await context
          .read<YouTubeChannelService>()
          .importChannel(url, sprache: _importLanguage);
      _sessionChannelIds.add(imported.id);
      _urlController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.t_import_wurde_gestartet)),
        );
      }
      await _loadChannels();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.t_fehler('${e}'))),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languages = context.watch<AuthProvider>().user?.verstandeneSprachen ??
        const ['de'];
    // Laufende Importe und in dieser Sitzung gestartete Importe werden immer
    // angezeigt, damit Fortschritt und Ergebnis sichtbar bleiben – auch wenn
    // die Import-Sprache (noch) nicht zu den Profilsprachen gehört.
    final visibleChannels = _channels
        .where((channel) =>
            channel.isImporting ||
            channel.isAnalyzing ||
            channel.status == 'pending' ||
            _sessionChannelIds.contains(channel.id) ||
            contentMatchesAnyLanguage(channel.sprache, languages))
        .toList(growable: false);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.navYouTubeChannel),
        actions: [
          IconButton(
            tooltip: l10n.refresh,
            onPressed: () => _loadChannels(),
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Import-Sprache und URL-Eingabe
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey('youtube-import-language-$_importLanguage'),
                  initialValue: _importLanguage,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.youtube_importLanguageLabel,
                    prefixIcon: Icon(Icons.translate),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: [
                    for (final code in ContentLanguageProvider.supportedCodes)
                      DropdownMenuItem<String>(
                        value: code,
                        child: Row(
                          children: [
                            LanguageFlag(code: code),
                            SizedBox(width: 8),
                            Text(LocaleProvider.languageNames[code] ?? code),
                          ],
                        ),
                      ),
                  ],
                  onChanged: _submitting
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _importLanguage = value);
                          }
                        },
                ),
                SizedBox(height: 12),
                TextField(
                  controller: _urlController,
                  focusNode: _focusNode,
                  textInputAction: TextInputAction.go,
                  onSubmitted: (_) => _importChannel(),
                  decoration: InputDecoration(
                    hintText: l10n.t_youtube_kanal_url_oder_kanal_id_eingeben,
                    prefixIcon: Icon(Icons.video_library_outlined),
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: FilledButton(
                        onPressed: _submitting ? null : _importChannel,
                        child: _submitting
                            ? SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.t_import),
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_error != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
          // Kanal-Liste
          Expanded(
            child: _loading
                ? Center(child: CircularProgressIndicator())
                : _channels.isEmpty
                    ? EmptyState(
                        icon: Icons.video_library_outlined,
                        title: l10n.t_noch_keine_kanale_importiert,
                        message: l10n.t_gib_oben_eine_youtube_kanal_url_ein_um_zu_starten,
                      )
                    : visibleChannels.isEmpty
                        ? EmptyState(
                            icon: Icons.video_library_outlined,
                            title: l10n.youtube_noChannelsInLanguage,
                            message: l10n.youtube_noChannelsInLanguageMessage,
                          )
                        : ListView(
                        padding: EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: theme.colorScheme.primary),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.t_kanale_werden_automatisch_analysiert_und_die_,
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),
                          ...visibleChannels.map((channel) => _ChannelCard(
                            channel: channel,
                            onTap: () async {
                              await context.push('/youtube-channel/${channel.id}');
                              if (mounted) await _loadChannels(silent: true);
                            },
                            onEdit: channel.canEdit
                                ? () => _changeLanguage(channel)
                                : null,
                            onDelete: channel.canDelete
                                ? () => _deleteChannel(channel)
                                : null,
                          )),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}

/// Kanal-Karte in der Liste.
class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.channel,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final YouTubeChannel channel;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Kanal-Banner oder Icon
              _channelAvatar(channel, context),
              SizedBox(width: 16),
              // Kanal-Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        LanguageFlag(code: channel.sprache),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            channel.kanalName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        _statusChip(context, channel),
                        SizedBox(width: 8),
                        Text(
                          l10n.treeNodeCard_videos('${channel.videoCount}'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (channel.nachricht != null)
                      Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          channel.nachricht!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (!channel.isDone && !channel.isFailed) ...[
                      SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: channel.fortschritt / 100,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ],
                  ],
                ),
              ),
              if (onEdit != null)
                IconButton(
                  tooltip: l10n.youtube_changeLanguage,
                  onPressed: onEdit,
                  icon: Icon(Icons.translate),
                ),
              if (onDelete != null)
                IconButton(
                  tooltip: l10n.youtube_deleteChannel,
                  onPressed: onDelete,
                  icon: Icon(Icons.close, color: theme.colorScheme.error),
                ),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _channelAvatar(YouTubeChannel channel, BuildContext context) {
    if (channel.kanalBanner != null && channel.kanalBanner!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          channel.kanalBanner!,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackAvatar(context),
        ),
      );
    }
    return _fallbackAvatar(context);
  }

  Widget _fallbackAvatar(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(Icons.person, color: Theme.of(context).colorScheme.onSecondaryContainer),
    );
  }

  Widget _statusChip(BuildContext context, YouTubeChannel channel) {
    late IconData icon;
    late String label;
    late Color color;

    switch (channel.status) {
      case 'importing':
        icon = Icons.sync;
        label = l10n.t_importiert('${channel.fortschritt}');
        color = Theme.of(context).colorScheme.primary;
        break;
      case 'analysing':
        icon = Icons.analytics;
        label = l10n.t_analyse_lauft;
        color = Theme.of(context).colorScheme.primary;
        break;
      case 'done':
        icon = Icons.check_circle;
        label = l10n.t_fertig;
        color = Theme.of(context).colorScheme.tertiary;
        break;
      case 'failed':
        icon = Icons.error;
        label = l10n.t_fehler_2;
        color = Theme.of(context).colorScheme.error;
        break;
      default:
        icon = Icons.hourglass_empty;
        label = l10n.t_in_der_warteschlange;
        color = Theme.of(context).colorScheme.onSurfaceVariant;
    }

    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label),
      visualDensity: VisualDensity.compact,
      backgroundColor: color.withValues(alpha: 0.12),
    );
  }
}
