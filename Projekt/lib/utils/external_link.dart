import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Öffnet eine externe URL im Browser. Zeigt eine Meldung, wenn kein Link
/// hinterlegt ist oder das Öffnen fehlschlägt.
Future<void> openExternalLink(
  BuildContext context,
  String? url, {
  String? fallbackQuery,
  String emptyMessage = 'Für diesen Eintrag ist noch kein Inhalt hinterlegt.',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final trimmed = url?.trim();

  Uri? uri;
  if (trimmed != null && trimmed.isNotEmpty) {
    uri = Uri.tryParse(trimmed);
  }
  if (uri == null && fallbackQuery != null && fallbackQuery.trim().isNotEmpty) {
    uri = Uri.https('www.youtube.com', '/results', {
      'search_query': fallbackQuery.trim(),
    });
  }

  if (uri == null) {
    messenger.showSnackBar(SnackBar(content: Text(emptyMessage)));
    return;
  }

  final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!opened) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Der Link konnte nicht geöffnet werden.')),
    );
  }
}

/// Baut eine YouTube-Such-URL aus Titel und Kanal.
Uri youtubeSearchUrl(String titel, [String? kanal]) {
  final query = [titel, if (kanal != null && kanal.isNotEmpty) kanal].join(' ');
  return Uri.https('www.youtube.com', '/results', {'search_query': query});
}
