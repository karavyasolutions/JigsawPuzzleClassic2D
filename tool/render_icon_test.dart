// Developer tool (not part of the app): renders the launcher icon PNGs into
// android/app/src/main/res/mipmap-*. Run from the project root with:
//   flutter test tool/render_icon_test.dart --dart-define=ICON_OUT=android/app/src/main/res
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/widgets/common/game_background.dart';

void paintIcon(Canvas c, double s, {bool round = false}) {
  final full = Rect.fromLTWH(0, 0, s, s);
  final shape = round
      ? (Path()..addOval(full))
      : (Path()..addRRect(RRect.fromRectAndRadius(full, Radius.circular(s * 0.22))));
  c.save();
  c.clipPath(shape);
  // Deep navy glossy background.
  c.drawRect(
    full,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(0, s),
        const [Color(0xFF2B6CFF), Color(0xFF1537A8), Color(0xFF0B1748)],
        const [0, 0.55, 1],
      ),
  );
  c.drawCircle(
    Offset(s * 0.3, s * 0.22),
    s * 0.55,
    Paint()
      ..shader = ui.Gradient.radial(Offset(s * 0.3, s * 0.22), s * 0.55, [
        const Color(0x55FFFFFF),
        const Color(0x00FFFFFF),
      ]),
  );

  // Big 3D puzzle piece.
  final piece = miniPiecePath(s * 0.5, tabs: const [1, 1, -1, -1]);
  c.save();
  c.translate(s * 0.47, s * 0.53);
  c.rotate(-0.18);
  // Depth (extruded side).
  for (var i = 8; i >= 1; i--) {
    c.save();
    c.translate(0, s * 0.006 * i);
    c.drawPath(piece, Paint()..color = const Color(0xFFB86A00));
    c.restore();
  }
  c.drawPath(
    piece.shift(Offset(0, s * 0.07)),
    Paint()
      ..color = const Color(0x66000000)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.03),
  );
  c.drawPath(
    piece,
    Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, -s * 0.3),
        Offset(0, s * 0.3),
        const [Color(0xFFFFE680), Color(0xFFFFC21A), Color(0xFFFF9500)],
        const [0, 0.5, 1],
      ),
  );
  // Gloss highlight on the top half.
  c.save();
  c.clipPath(piece);
  c.drawOval(
    Rect.fromCenter(center: Offset(-s * 0.05, -s * 0.2), width: s * 0.55, height: s * 0.28),
    Paint()..color = const Color(0x55FFFFFF),
  );
  c.restore();
  c.drawPath(
    piece,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.018
      ..color = const Color(0xFFFFF4C2),
  );
  c.restore();

  // Small cyan piece peeking at the top-right corner.
  final small = miniPiecePath(s * 0.2, tabs: const [-1, 1, 1, -1]);
  c.save();
  c.translate(s * 0.78, s * 0.22);
  c.rotate(0.35);
  c.drawPath(small.shift(Offset(0, s * 0.02)), Paint()..color = const Color(0xFF0A6E78));
  c.drawPath(
    small,
    Paint()
      ..shader = ui.Gradient.linear(Offset(0, -s * 0.1), Offset(0, s * 0.1), const [
        Color(0xFF8CFFF4),
        Color(0xFF19C6D6),
      ]),
  );
  c.restore();
  c.restore();
}

void main() {
  test('render launcher icons', () async {
    const out = String.fromEnvironment('ICON_OUT');
    if (out.isEmpty) return;
    const sizes = {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192};
    Future<void> write(String path, int size, bool round) async {
      final rec = ui.PictureRecorder();
      paintIcon(Canvas(rec), size.toDouble(), round: round);
      final img = await rec.endRecording().toImage(size, size);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    for (final e in sizes.entries) {
      await write('$out/mipmap-${e.key}/ic_launcher.png', e.value, false);
      await write('$out/mipmap-${e.key}/ic_launcher_round.png', e.value, true);
    }
    await write('/tmp/claude-1000/s/892999586136/scratchpad/icon_512.png', 512, false);
  });
}
