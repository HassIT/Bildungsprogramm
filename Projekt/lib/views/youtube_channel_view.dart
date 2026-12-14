import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../widgets/async_view.dart' show EmptyState;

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
  bool _loading = true;
  bool _submitting = false;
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
    _poller = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      _loadChannels(silent: true);
    });
  }

  Future<void> _importChannel() async {
    final url = _urlController.text.trim();
    if (url.isEmpty || _submitting) return;

    setState(() => _submitting = true);
    try {
      await context.read<YouTubeChannelService>().importChannel(url);
      _urlController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Import wurde gestartet.')),
        );
      }
      await _loadChannels();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fehler: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('YouTube-Kanal'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: () => _loadChannels(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // URL-Eingabe
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _urlController,
              focusNode: _focusNode,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => _importChannel(),
              decoration: InputDecoration(
                hintText: 'YouTube-Kanal-URL oder Kanal-ID eingeben …',
                prefixIcon: const Icon(Icons.video_library_outlined),
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    onPressed: _submitting ? null : _importChannel,
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Import'),
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                ? const Center(child: CircularProgressIndicator())
                : _channels.isEmpty
                    ? EmptyState(
                        icon: Icons.video_library_outlined,
                        title: 'Noch keine Kanäle importiert',
                        message: 'Gib oben eine YouTube-Kanal-URL ein, um zu starten.',
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.info_outline, color: theme.colorScheme.primary),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Kanäle werden automatisch analysiert und die Videos den passenden Wissensgebieten zugeordnet.',
                                    style: theme.textTheme.bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          ..._channels.map((channel) => _ChannelCard(
                            channel: channel,
                            onTap: () => context.push('/youtube-channel/${channel.id}'),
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
  const _ChannelCard({required this.channel, required this.onTap});

  final YouTubeChannel channel;
  final VoidCallback onTap;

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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Kanal-Banner oder Icon
              _channelAvatar(channel, context),
              const SizedBox(width: 16),
              // Kanal-Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      channel.kanalName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _statusChip(context, channel),
                        const SizedBox(width: 8),
                        Text(
                          '${channel.videoCount} Videos',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    if (channel.nachricht != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          channel.nachricht!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    if (!channel.isDone && !channel.isFailed) ...[
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: channel.fortschritt / 100,
                        minHeight: 4,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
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
        label = 'Importiert ${channel.fortschritt}%';
        color = Theme.of(context).colorScheme.primary;
        break;
      case 'analysing':
        icon = Icons.analytics;
        label = 'Analyse läuft';
        color = Theme.of(context).colorScheme.primary;
        break;
      case 'done':
        icon = Icons.check_circle;
        label = 'Fertig';
        color = Theme.of(context).colorScheme.tertiary;
        break;
      case 'failed':
        icon = Icons.error;
        label = 'Fehler';
        color = Theme.of(context).colorScheme.error;
        break;
      default:
        icon = Icons.hourglass_empty;
        label = 'In der Warteschlange';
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
