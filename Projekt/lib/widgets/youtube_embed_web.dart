// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import '../config/api_config.dart';

/// Bettet den YouTube-Player direkt in die Seite ein.
///
/// webOS lädt die App über `file://`. Ein `window.open` würde die App
/// verlassen, deshalb wird das Video als HTML-Iframe im Flutter-Canvas
/// dargestellt. YouTube verweigert das direkte Einbetten von `file://`
/// (Fehler 153), daher läuft der Player über eine kleine Seite auf dem
/// Backend-Ursprung (`/yt/?v=...`).
class YoutubeEmbed extends StatefulWidget {
  const YoutubeEmbed({super.key, required this.videoId});

  final String videoId;

  @override
  State<YoutubeEmbed> createState() => _YoutubeEmbedState();
}

class _YoutubeEmbedState extends State<YoutubeEmbed> {
  static int _instance = 0;

  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'youtube-embed-${widget.videoId}-${_instance++}';

    final iframe = html.IFrameElement()
      ..src = '${ApiConfig.baseUrl}/yt/?v=${Uri.encodeComponent(widget.videoId)}'
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%'
      ..allow =
          'accelerometer; autoplay; clipboard-write; encrypted-media; '
          'gyroscope; picture-in-picture; web-share'
      ..allowFullscreen = true;

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int id) => iframe);
  }

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
