// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;

/// Öffnet bzw. lädt eine Mediendatei über einen unsichtbaren Link.
void openMediaFile(String url, {String? fileName}) {
  final anchor = html.AnchorElement(href: url)
    ..target = '_blank'
    ..rel = 'noopener'
    ..style.display = 'none';
  if (fileName != null && fileName.isNotEmpty) {
    anchor.download = fileName;
  }
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}
