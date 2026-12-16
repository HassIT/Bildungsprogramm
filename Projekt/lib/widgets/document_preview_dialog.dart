import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../services/services.dart';
import 'file_opener.dart';

/// Öffnet die Vorschau eines Termin-Dokuments (Word, PDF, RTF, Text, Bild).
Future<void> showDocumentPreviewDialog(
  BuildContext context, {
  required String eventId,
  required EventDocument document,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _DocumentPreviewDialog(eventId: eventId, document: document),
  );
}

class _DocumentPreviewDialog extends StatefulWidget {
  const _DocumentPreviewDialog({required this.eventId, required this.document});

  final String eventId;
  final EventDocument document;

  @override
  State<_DocumentPreviewDialog> createState() => _DocumentPreviewDialogState();
}

class _DocumentPreviewDialogState extends State<_DocumentPreviewDialog> {
  late Future<DocumentPreview> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<DocumentPreview> _load() => context
      .read<EventService>()
      .fetchDocumentPreview(widget.eventId, widget.document.id);

  void _retry() {
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final document = widget.document;
    final downloadUrl =
        context.read<EventService>().mediaUrl(document.filePath);
    final size = MediaQuery.of(context).size;
    final maxWidth = size.width > 900 ? 760.0 : size.width * 0.92;
    final maxHeight = size.height > 900 ? 860.0 : size.height * 0.9;

    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          document.title,
                          style: theme.textTheme.titleLarge,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (document.description != null &&
                            document.description!.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              document.description!,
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
                  IconButton(
                    tooltip: 'Schließen',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<DocumentPreview>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Vorschau wird vorbereitet …'),
                        ],
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return _Message(
                      icon: Icons.error_outline,
                      message: 'Vorschau konnte nicht geladen werden.\n'
                          '${snapshot.error}',
                      onRetry: _retry,
                    );
                  }
                  final preview = snapshot.data!;
                  if (preview.isText) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: SelectableText(
                        (preview.text ?? '').trim().isEmpty
                            ? 'Das Dokument enthält keinen lesbaren Text.'
                            : preview.text!,
                        style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                      ),
                    );
                  }
                  if (preview.isPaged && preview.pages.isNotEmpty) {
                    return _PagesView(preview: preview);
                  }
                  return _Message(
                    icon: Icons.insert_drive_file_outlined,
                    message: preview.text ??
                        'Für dieses Dokument ist keine Vorschau verfügbar. '
                            'Bitte das Dokument herunterladen.',
                  );
                },
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (document.fileName != null) document.fileName!,
                        if (document.formattedSize.isNotEmpty)
                          document.formattedSize,
                      ].join(' · '),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Schließen'),
                  ),
                  if (downloadUrl != null) ...[
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => openMediaFile(
                        downloadUrl,
                        fileName: document.fileName,
                      ),
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Herunterladen'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PagesView extends StatelessWidget {
  const _PagesView({required this.preview});

  final DocumentPreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = preview.pages.length;
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: total + (preview.kind == 'pages' && total >= preview.maxPages ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index >= total) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Es werden die ersten $total Seiten angezeigt. '
              'Das vollständige Dokument lässt sich herunterladen.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }
        final page = preview.pages[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                page.url,
                fit: BoxFit.contain,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded || frame != null) return child;
                  return const AspectRatio(
                    aspectRatio: 1 / 1.414,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
                errorBuilder: (_, __, ___) => Container(
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Seite konnte nicht geladen werden.'),
                ),
              ),
            ),
            if (total > 1)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Seite ${index + 1} von $total',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.message, this.onRetry});

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Erneut versuchen'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
