import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/inline_video_player.dart';
import '../widgets/media_picker.dart';

class ErklaervideoView extends StatefulWidget {
  const ErklaervideoView({super.key});

  @override
  State<ErklaervideoView> createState() => _ErklaervideoViewState();
}

class _ErklaervideoViewState extends State<ErklaervideoView> {
  final _titelController = TextEditingController();
  final _promptController = TextEditingController();
  final _dauerController = TextEditingController(text: '30');

  final List<PickedFile> _images = [];
  PickedFile? _video;

  bool _submitting = false;
  SchedulerTask? _task;
  Timer? _pollTimer;
  late Future<List<Erklaervideo>> _videosFuture;

  @override
  void initState() {
    super.initState();
    _videosFuture = _loadVideos();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _titelController.dispose();
    _promptController.dispose();
    _dauerController.dispose();
    super.dispose();
  }

  Future<List<Erklaervideo>> _loadVideos() =>
      context.read<ErklaervideoService>().fetchVideos();

  void _refreshVideos() {
    setState(() => _videosFuture = _loadVideos());
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addImages() async {
    try {
      final files = await pickImages();
      if (!mounted || files.isEmpty) return;
      setState(() => _images.addAll(files));
    } catch (error) {
      _showError('Bilder konnten nicht ausgewählt werden: $error');
    }
  }

  Future<void> _addVideo() async {
    try {
      final file = await pickVideo();
      if (!mounted || file == null) return;
      setState(() => _video = file);
    } catch (error) {
      _showError('Video konnte nicht ausgewählt werden: $error');
    }
  }

  Future<void> _submit() async {
    final prompt = _promptController.text.trim();
    if (prompt.length < 10) {
      _showError('Bitte beschreibe den Inhalt mit mindestens 10 Zeichen.');
      return;
    }

    final dauerText = _dauerController.text.trim();
    final dauer = dauerText.isEmpty ? null : int.tryParse(dauerText);
    if (dauerText.isNotEmpty && (dauer == null || dauer < 5 || dauer > 120)) {
      _showError('Bitte eine Videolänge zwischen 5 und 120 Sekunden angeben.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final task = await context.read<ErklaervideoService>().create(
            prompt: prompt,
            titel: _titelController.text,
            dauerSekunden: dauer,
            images: List.unmodifiable(_images),
            video: _video,
          );
      if (!mounted) return;
      setState(() {
        _task = task;
        _submitting = false;
      });
      _startPolling();
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _showError('Auftrag konnte nicht angelegt werden: $error');
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 2), (_) => _poll());
  }

  Future<void> _poll() async {
    final task = _task;
    if (task == null) return;
    try {
      final updated = await context.read<ErklaervideoService>().fetchTask(task.id);
      if (!mounted) return;
      setState(() => _task = updated);
      if (updated.isDone) {
        _pollTimer?.cancel();
        _pollTimer = null;
        _refreshVideos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Erklär-Video ist fertig.')),
          );
        }
      } else if (updated.isFailed) {
        _pollTimer?.cancel();
        _pollTimer = null;
      }
    } catch (_) {
      // Netzwerkfehler: beim nächsten Tick erneut versuchen.
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Erklär-Video erstellen'),
        actions: [
          IconButton(
            tooltip: 'Aktualisieren',
            onPressed: _refreshVideos,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                'Aus deinem Prompt – optional mit Referenzbildern und -video – '
                'entsteht ein Erklärvideo, gerendert mit HyperFrames und ffmpeg.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _buildForm(theme),
              if (_task != null) ...[
                const SizedBox(height: 16),
                _ProgressCard(task: _task!, onRetry: _poll),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Icon(Icons.movie_outlined, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Fertige Erklär-Videos',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              FutureBuilder<List<Erklaervideo>>(
                future: _videosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return _InfoBox(
                      icon: Icons.error_outline,
                      text: 'Videos konnten nicht geladen werden: ${snapshot.error}',
                    );
                  }
                  final videos = snapshot.data ?? const <Erklaervideo>[];
                  if (videos.isEmpty) {
                    return const _InfoBox(
                      icon: Icons.video_library_outlined,
                      text: 'Noch keine Erklär-Videos vorhanden. Der erste Auftrag erscheint hier nach dem Rendern.',
                    );
                  }
                  return Column(
                    children: [
                      for (final video in videos)
                        _ErklaervideoCard(
                          video: video,
                          service: context.read<ErklaervideoService>(),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm(ThemeData theme) {
    final busy = _submitting || (_task?.isActive ?? false);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Neuen Auftrag anlegen',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titelController,
              enabled: !busy,
              decoration: const InputDecoration(
                labelText: 'Titel (optional)',
                hintText: 'z. B. Warum gibt es Jahreszeiten?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _dauerController,
              enabled: !busy,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Länge des Videos (Sekunden)',
                hintText: 'z. B. 30',
                helperText: 'Zwischen 5 und 120 Sekunden – leer lassen für automatische Länge.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _promptController,
              enabled: !busy,
              minLines: 4,
              maxLines: 8,
              maxLength: 8000,
              decoration: const InputDecoration(
                labelText: 'Prompt / Inhalt',
                hintText: 'Beschreibe, was das Video erklären soll. '
                    'Absätze werden als Kapitel übernommen.',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Referenzbilder (optional)',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : _addImages,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Bilder hinzufügen'),
                ),
                for (var i = 0; i < _images.length; i++)
                  _ImagePreview(
                    file: _images[i],
                    onRemove: busy
                        ? null
                        : () => setState(() => _images.removeAt(i)),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'Referenzvideo (optional)',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : _addVideo,
                  icon: const Icon(Icons.video_file_outlined, size: 18),
                  label: const Text('Video auswählen'),
                ),
                if (_video != null)
                  SizedBox(
                    width: 380,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_video!.previewUrl != null)
                          InlineVideoPlayer(
                            url: _video!.previewUrl!,
                            title: _video!.name,
                          )
                        else
                          InputChip(
                            avatar: const Icon(Icons.movie_outlined, size: 16),
                            label: Text(_video!.name),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${_video!.name} · ${_video!.formattedSize}',
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Video entfernen',
                                visualDensity: VisualDensity.compact,
                                onPressed: busy
                                    ? null
                                    : () => setState(() => _video = null),
                                icon: const Icon(Icons.close, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome, size: 18),
                  label: Text(_submitting ? 'Wird hochgeladen …' : 'Video erstellen'),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Der Auftrag läuft asynchron im Hintergrund. '
                    'Du kannst die Seite verlassen und später wiederkommen.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.task, required this.onRetry});

  final SchedulerTask task;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final failed = task.isFailed;
    final done = task.isDone;
    final color = failed
        ? theme.colorScheme.error
        : done
            ? Colors.green
            : theme.colorScheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  failed
                      ? Icons.error_outline
                      : done
                          ? Icons.check_circle_outline
                          : Icons.sync,
                  color: color,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    failed
                        ? 'Auftrag fehlgeschlagen'
                        : done
                            ? 'Erklär-Video fertig'
                            : 'Erklär-Video wird erzeugt',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!failed && !done)
                  IconButton(
                    tooltip: 'Aktualisieren',
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: failed ? 1 : task.fortschritt / 100,
                minHeight: 10,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${task.fortschritt}% · ${task.nachricht ?? 'In Warteschlange'}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: failed ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (task.dauerSekunden != null) ...[
              const SizedBox(height: 4),
              Text(
                'Geplante Länge: ${task.dauerSekunden} Sekunden',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (failed && task.fehler != null && task.fehler!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                task.fehler!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ErklaervideoCard extends StatefulWidget {
  const _ErklaervideoCard({required this.video, required this.service});

  final Erklaervideo video;
  final ErklaervideoService service;

  @override
  State<_ErklaervideoCard> createState() => _ErklaervideoCardState();
}

class _ErklaervideoCardState extends State<_ErklaervideoCard> {
  bool _expanded = false;

  String _duration(double? seconds) {
    if (seconds == null || seconds <= 0) return '';
    final total = seconds.round();
    final minutes = total ~/ 60;
    final rest = total % 60;
    return '$minutes:${rest.toString().padLeft(2, '0')}';
  }

  String _size(int? bytes) {
    if (bytes == null || bytes <= 0) return '';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final video = widget.video;
    final thumbnail = widget.service.thumbnailUrl(video);
    final meta = [
      Fmt.date(video.createdAt),
      if (_duration(video.dauerSekunden).isNotEmpty) _duration(video.dauerSekunden),
      if (_size(video.groesseBytes).isNotEmpty) _size(video.groesseBytes),
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 160,
                      height: 90,
                      child: thumbnail != null
                          ? Image.network(
                              thumbnail,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _thumbFallback(theme),
                            )
                          : _thumbFallback(theme),
                    ),
                  ),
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
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meta,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InlineVideoPlayer(
                    url: widget.service.videoUrl(video),
                    title: video.titel,
                  ),
                  if (video.prompt != null && video.prompt!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Prompt',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video.prompt!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (video.sprachtext != null && video.sprachtext!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      'Gesprochener Text (lokal per TTS)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video.sprachtext!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _thumbFallback(ThemeData theme) {
    return Container(
      color: theme.colorScheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.movie_creation_outlined,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.file, this.onRemove});

  final PickedFile file;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 150,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(
                  file.bytes,
                  width: 150,
                  height: 94,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 150,
                    height: 94,
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: Material(
                  color: Colors.black54,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onRemove,
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            file.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            file.formattedSize,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
