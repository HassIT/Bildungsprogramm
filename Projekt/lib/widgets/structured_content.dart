import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Stellt standardisierte Inhalte einheitlich dar.
///
/// Unterstützt eine bewusst kleine Auswahl an Auszeichnungen:
/// Überschriften (`#`, `##`, `###`), Aufzählungen (`-`), nummerierte
/// Listen (`1.`) und Absätze. Fettdruck über `**…**`.
class StructuredContent extends StatelessWidget {
  const StructuredContent(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final blocks = _parse(text, theme);
    if (blocks.isEmpty) {
      return Text(
        l.structuredContent_empty,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          blocks[i],
        ],
      ],
    );
  }

  List<Widget> _parse(String text, ThemeData theme) {
    final widgets = <Widget>[];
    final lines = text.replaceAll('\r\n', '\n').split('\n');
    final paragraph = <String>[];

    void flushParagraph() {
      if (paragraph.isEmpty) return;
      widgets.add(
        Text.rich(
          TextSpan(children: _inline(paragraph.join(' '), theme)),
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
        ),
      );
      paragraph.clear();
    }

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();

      if (trimmed.isEmpty) {
        flushParagraph();
        continue;
      }

      final heading = RegExp(r'^(#{1,3})\s+(.*)$').firstMatch(trimmed);
      if (heading != null) {
        flushParagraph();
        final level = heading.group(1)!.length;
        final style = switch (level) {
          1 => theme.textTheme.headlineSmall,
          2 => theme.textTheme.titleMedium,
          _ => theme.textTheme.titleSmall,
        };
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: level == 1 ? 4 : 8),
            child: Text(
              heading.group(2)!,
              style: style?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        );
        continue;
      }

      final bullet = RegExp(r'^[-*]\s+(.*)$').firstMatch(trimmed);
      if (bullet != null) {
        flushParagraph();
        widgets.add(_listItem(theme, '•', bullet.group(1)!));
        continue;
      }

      final timestamp = RegExp(r'^(\d{1,2}:\d{2})\s*[–-]\s*(.*)$').firstMatch(trimmed);
      if (timestamp != null) {
        flushParagraph();
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    timestamp.group(1)!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    timestamp.group(2)!,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        continue;
      }

      final numbered = RegExp(r'^(\d+)[.)]\s+(.*)$').firstMatch(trimmed);
      if (numbered != null) {
        flushParagraph();
        widgets.add(_listItem(theme, '${numbered.group(1)}.', numbered.group(2)!));
        continue;
      }

      paragraph.add(trimmed);
    }
    flushParagraph();
    return widgets;
  }

  Widget _listItem(ThemeData theme, String marker, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: marker == '•' ? 18 : 26,
            child: Text(
              marker,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
                height: 1.55,
              ),
            ),
          ),
          Expanded(
            child: Text.rich(
              TextSpan(children: _inline(value, theme)),
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
          ),
        ],
      ),
    );
  }

  /// Wandelt `**fett**` in TextSpans um.
  List<InlineSpan> _inline(String text, ThemeData theme) {
    final spans = <InlineSpan>[];
    final pattern = RegExp(r'\*\*(.+?)\*\*');
    var start = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
      start = match.end;
    }
    if (start < text.length) {
      spans.add(TextSpan(text: text.substring(start)));
    }
    return spans;
  }
}
