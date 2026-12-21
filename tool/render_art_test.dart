// Developer tool (not part of the app): renders the artwork into contact
// sheets so the pictures can be reviewed. Run with:
//   flutter test tool/render_art_test.dart --dart-define=ART_OUT=/some/folder
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/art/art_kit.dart';
import 'package:jigsaw_puzzle/art/art_library.dart';

void main() {
  test('render contact sheets', () async {
    const out = String.fromEnvironment('ART_OUT');
    if (out.isEmpty) return;
    const only = String.fromEnvironment('ART_ONLY');
    final keys = ArtLibrary.scenes.keys.where((k) => only.isEmpty || only.split(',').contains(k)).toList();
    const perSheet = 8;
    for (var s = 0; s * perSheet < keys.length; s++) {
      final chunk = keys.skip(s * perSheet).take(perSheet).toList();
      const tw = 512.0, th = 384.0;
      final rec = ui.PictureRecorder();
      final c = Canvas(rec);
      for (var i = 0; i < chunk.length; i++) {
        c.save();
        c.translate((i % 4) * tw, (i ~/ 4) * th);
        c.clipRect(const Rect.fromLTWH(0, 0, tw, th));
        c.scale(tw / kW, th / kH);
        ArtLibrary.scenes[chunk[i]]!(c);
        c.restore();
      }
      final img = await rec.endRecording().toImage((tw * 4).toInt(), (th * 2).toInt());
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      File('$out/sheet_$s.png').writeAsBytesSync(bytes!.buffer.asUint8List());
    }
  });
}
