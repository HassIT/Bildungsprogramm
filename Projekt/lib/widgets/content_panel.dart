import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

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
      padding: EdgeInsets.fromLTRB(20, 12, 12, 20),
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
                  tooltip: l10n.close,
                  visualDensity: VisualDensity.compact,
                  onPressed: onClose,
                  icon: Icon(Icons.close, size: 20),
                ),
            ],
          ),
          if (meta.isNotEmpty) ...[
            SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: meta),
          ],
          if (description != null && description!.trim().isNotEmpty) ...[
            SizedBox(height: 14),
            Text(
              description!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ],
          SizedBox(height: 16),
          Divider(height: 1),
          SizedBox(height: 16),
          if (sectionTitle != null) ...[
            Text(
              sectionTitle!,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(height: 10),
          ],
          child,
        ],
      ),
    );
  }
}
