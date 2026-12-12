// ignore_for_file: avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import '../models/erklaervideo.dart';

Future<List<PickedFile>> pickImages() => _pick(
      accept: 'image/jpeg,image/png,image/webp,image/gif',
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
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);
      await reader.onLoad.first;
      final buffer = reader.result;
      if (buffer is ByteBuffer) {
        picked.add(PickedFile(
          name: file.name,
          bytes: Uint8List.view(buffer),
          mimeType: file.type.isEmpty ? 'application/octet-stream' : file.type,
        ));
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
