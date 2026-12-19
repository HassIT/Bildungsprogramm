import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import '../utils/utils.dart';
import '../widgets/inline_video_player.dart';
import '../widgets/media_picker.dart';
import '../l10n/l10n.dart';
import '../widgets/language_selector.dart';

String _videoTitle(Erklaervideo video) =>
    video.titel == 'Erklärvideo' ? l10n.navExplainerVideo : video.titel;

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
    setState(() {
      _videosFuture = _loadVideos();
    });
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
      _showError(l10n.t_bilder_konnten_nicht_ausgewahlt_werden('${error}'));
    }
  }

  Future<void> _addVideo() async {
    try {
      final file = await pickVideo();
      if (!mounted || file == null) return;
      setState(() {
      _video = file;
    });
    } catch (error) {
      _showError(l10n.t_video_konnte_nicht_ausgewahlt_werden('${error}'));
    }
  }

  Future<void> _submit() async {
    final prompt = _promptController.text.trim();
    if (prompt.length < 10) {
      _showError(l10n.t_bitte_beschreibe_den_inhalt_mit_mindestens_10_zeichen);
      return;
    }

    final dauerText = _dauerController.text.trim();
    final dauer = dauerText.isEmpty ? null : int.tryParse(dauerText);
    if (dauerText.isNotEmpty && (dauer == null || dauer < 5 || dauer > 120)) {
      _showError(l10n.t_bitte_eine_videolange_zwischen_5_und_120_seku);
      return;
    }

    setState(() {
      _submitting = true;
    });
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
      setState(() {
      _submitting = false;
    });
      _showError(l10n.t_auftrag_konnte_nicht_angelegt_werden('${error}'));
    }
  }

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(Duration(seconds: 2), (_) => _poll());
  }

  Future<void> _poll() async {
    final task = _task;
    if (task == null) return;
    try {
      final updated = await context.read<ErklaervideoService>().fetchTask(task.id);
      if (!mounted) return;
      setState(() {
      _task = updated;
    });
      if (updated.isDone) {
        _pollTimer?.cancel();
        _pollTimer = null;
        _refreshVideos();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.t_erklar_video_ist_fertig)),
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
        title: Text(l10n.t_erklar_video_erstellen),
        actions: [
          const LanguageSelector(compact: true),
          IconButton(
            tooltip: l10n.refresh,
            onPressed: _refreshVideos,
            icon: Icon(Icons.refresh),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 1100),
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text(
                l10n.t_aus_deinem_prompt_optional_mit_referenzbilder,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 16),
              _buildForm(theme),
              if (_task != null) ...[
                SizedBox(height: 16),
                _ProgressCard(task: _task!, onRetry: _poll),
              ],
              SizedBox(height: 24),
              Row(
                children: [
                  Icon(Icons.movie_outlined, color: theme.colorScheme.primary),
                  SizedBox(width: 8),
                  Text(
                    l10n.t_fertige_erklar_videos,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              FutureBuilder<List<Erklaervideo>>(
                future: _videosFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snapshot.hasError) {
                    return _InfoBox(
                      icon: Icons.error_outline,
                      text: l10n.t_videos_konnten_nicht_geladen_werden('${snapshot.error}'),
                    );
                  }
                  final videos = snapshot.data ?? <Erklaervideo>[];
                  if (videos.isEmpty) {
                    return _InfoBox(
                      icon: Icons.video_library_outlined,
                      text: l10n.t_noch_keine_erklar_videos_vorhanden_der_erste_,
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
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.t_neuen_auftrag_anlegen,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 16),
            TextField(
              controller: _titelController,
              enabled: !busy,
              decoration: InputDecoration(
                labelText: l10n.t_titel_optional,
                hintText: l10n.t_z_b_warum_gibt_es_jahreszeiten,
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _dauerController,
              enabled: !busy,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.t_lange_des_videos_sekunden,
                hintText: 'z. B. 30',
                helperText: l10n.t_zwischen_5_und_120_sekunden_leer_lassen_fur_a,
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: _promptController,
              enabled: !busy,
              minLines: 4,
              maxLines: 8,
              maxLength: 8000,
              decoration: InputDecoration(
                labelText: l10n.t_prompt_inhalt,
                hintText: l10n.t_beschreibe_was_das_video_erklaren_soll_absatz,
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            SizedBox(height: 4),
            Text(
              l10n.t_referenzbilder_optional,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : _addImages,
                  icon: Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: Text(l10n.t_bilder_hinzufugen),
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
            SizedBox(height: 14),
            Text(
              l10n.t_referenzvideo_optional,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [
                OutlinedButton.icon(
                  onPressed: busy ? null : _addVideo,
                  icon: Icon(Icons.video_file_outlined, size: 18),
                  label: Text(l10n.t_video_auswahlen),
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
                            avatar: Icon(Icons.movie_outlined, size: 16),
                            label: Text(_video!.name),
                          ),
                        Padding(
                          padding: EdgeInsets.only(top: 4),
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
                                tooltip: l10n.t_video_entfernen,
                                visualDensity: VisualDensity.compact,
                                onPressed: busy
                                    ? null
                                    : () => setState(() => _video = null),
                                icon: Icon(Icons.close, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            SizedBox(height: 18),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: busy ? null : _submit,
                  icon: _submitting
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.auto_awesome, size: 18),
                  label: Text(_submitting ? l10n.t_wird_hochgeladen : l10n.t_video_erstellen),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    l10n.t_der_auftrag_lauft_asynchron_im_hintergrund_du,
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
        padding: EdgeInsets.all(20),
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
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    failed
                        ? l10n.t_auftrag_fehlgeschlagen
                        : done
                            ? l10n.t_erklar_video_fertig
                            : l10n.t_erklar_video_wird_erzeugt,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!failed && !done)
                  IconButton(
                    tooltip: l10n.refresh,
                    onPressed: onRetry,
                    icon: Icon(Icons.refresh),
                  ),
              ],
            ),
            SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: failed ? 1 : task.fortschritt / 100,
                minHeight: 10,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: color,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '${task.fortschritt}% · ${task.nachricht ?? l10n.videoTask_queued}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: failed ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (task.dauerSekunden != null) ...[
              SizedBox(height: 4),
              Text(
                l10n.t_geplante_lange_sekunden('${task.dauerSekunden}'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (failed && task.fehler != null && task.fehler!.isNotEmpty) ...[
              SizedBox(height: 8),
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
    return l10n.t_mb('${(bytes / (1024 * 1024)).toStringAsFixed(1)}');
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
      margin: EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: EdgeInsets.all(10),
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
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _videoTitle(video),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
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
            Divider(height: 1),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InlineVideoPlayer(
                    url: widget.service.videoUrl(video),
                    title: _videoTitle(video),
                  ),
                  if (video.prompt != null && video.prompt!.isNotEmpty) ...[
                    SizedBox(height: 14),
                    Text(
                      l10n.t_prompt,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      video.prompt!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (video.sprachtext != null && video.sprachtext!.isNotEmpty) ...[
                    SizedBox(height: 14),
                    Text(
                      l10n.t_gesprochener_text_lokal_per_tts,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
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
                    child: Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              Positioned(
                top: 2,
                right: 2,
                child: Material(
                  color: Colors.black54,
                  shape: CircleBorder(),
                  child: InkWell(
                    customBorder: CircleBorder(),
                    onTap: onRemove,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.close, size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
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
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          SizedBox(width: 12),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
