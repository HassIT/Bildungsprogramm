// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:typed_data';

import '../models/erklaervideo.dart';

/// Einige TV-Browser (webOS) können Videos nicht von `blob:`-URLs laden.
/// Dort wird für die Vorschau eine `data:`-URL verwendet; oberhalb der
/// Größenbegrenzung bleibt die Vorschau aus (die Datei wird trotzdem
/// hochgeladen).
const int _maxDataPreviewBytes = 48 * 1024 * 1024;

String? _previewUrlFor(Uint8List bytes, String mimeType) {
  final ua = html.window.navigator.userAgent.toLowerCase();
  final isTv = ua.contains('web0s') || ua.contains('webos') || ua.contains('smarttv');
  if (!isTv) {
    return html.Url.createObjectUrlFromBlob(html.Blob([bytes], mimeType));
  }
  if (bytes.lengthInBytes > _maxDataPreviewBytes) return null;
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}

Future<List<PickedFile>> pickImages() => _pick(
      accept: 'image/jpeg,image/png,image/webp,image/gif',
      multiple: true,
    );

Future<PickedFile?> pickImage() async {
  final files = await _pick(
    accept: 'image/jpeg,image/png,image/webp,image/gif',
    multiple: false,
  );
  return files.isEmpty ? null : files.first;
}

/// Dokumente (PDF, Office, Text, Bilder) zur Beschreibung eines Termins.
Future<List<PickedFile>> pickDocuments() => _pick(
      accept: '.pdf,.txt,.md,.csv,.rtf,.doc,.docx,.odt,.xls,.xlsx,.ods,'
          '.ppt,.pptx,.odp,.jpg,.jpeg,.png,.webp,.gif',
      multiple: true,
    );

Future<PickedFile?> pickVideo() async {
  final files = await _pick(
    accept: 'video/mp4,video/webm,video/quicktime,video/x-matroska',
    multiple: false,
  );
  return files.isEmpty ? null : files.first;
}

Future<List<PickedFile>> _pick({
  required String accept,
  required bool multiple,
}) async {
  final input = html.FileUploadInputElement()
    ..accept = accept
    ..multiple = multiple
    ..style.display = 'none';

  html.document.body?.append(input);

  final completer = Completer<List<PickedFile>>();
  late StreamSubscription<html.Event> changeSub;
  late StreamSubscription<html.Event> focusSub;

  Future<void> finish() async {
    if (completer.isCompleted) return;
    final files = input.files ?? const <html.File>[];
    final picked = <PickedFile>[];
    for (final file in files) {
      try {
        final reader = html.FileReader();
        final loaded = reader.onLoad.first;
        final failed = reader.onError.first;
        reader.readAsArrayBuffer(file);
        await Future.any([loaded, failed]);
        if (reader.error != null) continue;
        final result = reader.result;
        Uint8List? bytes;
        if (result is ByteBuffer) {
          bytes = Uint8List.view(result);
        } else if (result is Uint8List) {
          bytes = result;
        }
        if (bytes == null || bytes.isEmpty) continue;
        final mimeType = file.type.isEmpty ? 'application/octet-stream' : file.type;
        picked.add(PickedFile(
          name: file.name,
          bytes: bytes,
          mimeType: mimeType,
          previewUrl: _previewUrlFor(bytes, mimeType),
        ));
      } catch (_) {
        // Datei überspringen; die übrigen Auswahlen bleiben erhalten.
      }
    }
    await changeSub.cancel().catchError((_) {});
    await focusSub.cancel().catchError((_) {});
    input.remove();
    if (!completer.isCompleted) completer.complete(picked);
  }

  changeSub = input.onChange.listen((_) => finish());
  // Der Browser meldet keinen Abbruch; beim Zurückkehren zum Fenster ohne
  // Dateien wird die Auswahl als abgebrochen behandelt.
  focusSub = html.window.onFocus.listen((_) {
    Future<void>.delayed(const Duration(milliseconds: 700), () {
      if ((input.files?.isEmpty ?? true) && !completer.isCompleted) {
        finish();
      }
    });
  });

  input.click();
  return completer.future;
}
