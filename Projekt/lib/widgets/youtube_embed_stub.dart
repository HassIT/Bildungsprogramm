import 'package:flutter/material.dart';

/// Platzhalter für Plattformen ohne HTML-Iframe (z. B. Android/iOS).
///
/// Der eingebettete YouTube-Player wird nur im Web (webOS) verwendet.
class YoutubeEmbed extends StatelessWidget {
  const YoutubeEmbed({super.key, required this.videoId});

  final String videoId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Text(
        'Das Video kann in der Web-App abgespielt werden.',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium,
      ),
    );
  }
}
