import 'package:flutter/material.dart';

/// Einheitlicher Rahmen für eingebettete Inhalte (Materialien und Videos).
///
/// Titel, Metadaten und Beschreibung werden immer gleich angeordnet, der
/// eigentliche Inhalt folgt unter einer Trennlinie.
class ContentPanel extends StatelessWidget {
  const ContentPanel({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.meta = const [],
    this.sectionTitle,
    this.onClose,
  });

  final String title;
  final String? description;
  final List<Widget> meta;
  final String? sectionTitle;
  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onClose != null)
                IconButton(
                  tooltip: 'Schließen',
                  visualDensity: VisualDensity.compact,
                  onPressed: onClose,
                  icon: const Icon(Icons.close, size: 20),
                ),
            ],
          ),
          if (meta.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: meta),
          ],
          if (description != null && description!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              description!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          if (sectionTitle != null) ...[
            Text(
              sectionTitle!,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 10),
          ],
          child,
        ],
      ),
    );
  }
}
