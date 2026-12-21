import 'dart:math' as math;
import 'dart:ui';

import '../core/utils/seeded_random.dart';
import 'art_kit.dart';

void _petalRing(
  Canvas c,
  Offset center,
  double radius,
  int n,
  double len,
  double width,
  Color color, {
  double offset = 0,
}) {
  for (var k = 0; k < n; k++) {
    final a = offset + k / n * math.pi * 2;
    c.save();
    c.translate(center.dx + math.cos(a) * radius, center.dy + math.sin(a) * radius);
    c.rotate(a + math.pi / 2);
    final p = Path()
      ..moveTo(0, len / 2)
      ..quadraticBezierTo(width, 0, 0, -len / 2)
      ..quadraticBezierTo(-width, 0, 0, len / 2)
      ..close();
    c.drawPath(p, fill(color));
    c.restore();
  }
}

void _dotRing(Canvas c, Offset center, double radius, int n, double r, Color color) {
  for (var k = 0; k < n; k++) {
    final a = k / n * math.pi * 2;
    c.drawCircle(center + Offset(math.cos(a), math.sin(a)) * radius, r, fill(color));
  }
}

void sceneRangoli(Canvas c) {
  // Floor tiles.
  c.drawRect(const Rect.fromLTWH(0, 0, kW, kH), fill(const Color(0xFF7A4A3A)));
  for (var y = 0.0; y < kH; y += 96) {
    for (var x = 0.0; x < kW; x += 96) {
      c.drawRect(
        Rect.fromLTWH(x + 2, y + 2, 92, 92),
        fill(((x + y) / 96).round().isEven ? const Color(0xFF8A5644) : const Color(0xFF7E4C3C)),
      );
    }
  }
  const o = Offset(512, 384);
  c.drawCircle(o, 360, fill(const Color(0x22000000)));
  _petalRing(c, o, 300, 24, 110, 40, const Color(0xFFFF4081));
  _petalRing(c, o, 300, 24, 70, 22, const Color(0xFFFFEB3B));
  c.drawCircle(o, 250, fill(const Color(0xFF7B1FA2)));
  _dotRing(c, o, 238, 48, 7, const Color(0xFFFFFFFF));
  _petalRing(c, o, 180, 16, 120, 46, const Color(0xFF00BCD4), offset: 0.1);
  _petalRing(c, o, 180, 16, 70, 24, const Color(0xFFFFFFFF), offset: 0.1);
  c.drawCircle(o, 130, fill(const Color(0xFFFF9800)));
  _petalRing(c, o, 90, 12, 90, 36, const Color(0xFFE91E63));
  _petalRing(c, o, 90, 12, 50, 18, const Color(0xFFFFEB3B));
  c.drawCircle(o, 50, fill(const Color(0xFF4CAF50)));
  _dotRing(c, o, 34, 12, 6, const Color(0xFFFFFFFF));
  c.drawCircle(o, 18, fill(const Color(0xFFFFEB3B)));
  // Corner diyas.
  for (final p in [const Offset(90, 90), const Offset(934, 90), const Offset(90, 678), const Offset(934, 678)]) {
    _diya(c, p, 0.7);
  }
  // Marigold petals scattered.
  final r = SeededRandom(5);
  for (var i = 0; i < 60; i++) {
    final p = Offset(r.range(0, kW), r.range(0, kH));
    if ((p - o).distance < 380) continue;
    c.drawCircle(p, r.range(5, 10), fill(r.nextBool() ? const Color(0xFFFFA000) : const Color(0xFFFF6F00)));
  }
}

void _diya(Canvas c, Offset p, double s) {
  c.drawCircle(
    p - Offset(0, 40 * s),
    70 * s,
    rad(p - Offset(0, 40 * s), 70 * s, const [Color(0x88FFD54F), Color(0x00FFD54F)]),
  );
  final bowl = Path()
    ..moveTo(p.dx - 60 * s, p.dy - 10 * s)
    ..quadraticBezierTo(p.dx, p.dy + 60 * s, p.dx + 60 * s, p.dy - 10 * s)
    ..lineTo(p.dx + 74 * s, p.dy - 22 * s)
    ..quadraticBezierTo(p.dx, p.dy - 4 * s, p.dx - 60 * s, p.dy - 10 * s)
    ..close();
  c.drawPath(bowl, vgrad(p.dy - 22 * s, p.dy + 40 * s, const [Color(0xFFE0703A), Color(0xFF9A3A1A)]));
  for (var k = -2; k <= 2; k++) {
    c.drawCircle(p + Offset(k * 18.0 * s, 14 * s), 4 * s, fill(const Color(0xFFFFD54F)));
  }
  final flame = Path()
    ..moveTo(p.dx + 50 * s, p.dy - 18 * s)
    ..quadraticBezierTo(p.dx + 30 * s, p.dy - 50 * s, p.dx + 52 * s, p.dy - 85 * s)
    ..quadraticBezierTo(p.dx + 72 * s, p.dy - 50 * s, p.dx + 50 * s, p.dy - 18 * s)
    ..close();
  c.drawPath(
    flame,
    vgrad(p.dy - 85 * s, p.dy - 18 * s, const [Color(0xFFFFF59D), Color(0xFFFFB300), Color(0xFFFF6F00)]),
  );
}

void sceneDiyas(Canvas c) {
  sky(c, const [Color(0xFF1A0B2E), Color(0xFF3A1452), Color(0xFF5A1E5E)], const [0, 0.6, 1]);
  final r = SeededRandom(11);
  for (var i = 0; i < 70; i++) {
    final p = Offset(r.range(0, kW), r.range(0, 420));
    c.drawCircle(p, r.range(10, 40), fill(withA(const Color(0xFFFFC107), r.range(0.04, 0.12))));
  }
  // String lights.
  for (var row = 0; row < 3; row++) {
    final path = Path()..moveTo(0, 60.0 + row * 70);
    path.quadraticBezierTo(kW / 2, 140.0 + row * 70, kW, 60.0 + row * 70);
    c.drawPath(path, stroke(const Color(0xFF3A2A3A), 2));
    for (var k = 0; k < 18; k++) {
      final t = k / 17;
      final x = t * kW;
      final y = (1 - t) * (1 - t) * (60 + row * 70) + 2 * (1 - t) * t * (140 + row * 70) + t * t * (60 + row * 70);
      final col = [
        const Color(0xFFFFD54F),
        const Color(0xFFFF7043),
        const Color(0xFF4DD0E1),
        const Color(0xFFF06292),
      ][(k + row) % 4];
      c.drawCircle(Offset(x, y + 8), 16, fill(withA(col, 0.3)));
      c.drawCircle(Offset(x, y + 8), 6, fill(col));
    }
  }
  // Ledge with rangoli border.
  c.drawRect(const Rect.fromLTWH(0, 470, kW, 300), vgrad(470, kH, const [Color(0xFF8A3A2A), Color(0xFF4A1A14)]));
  for (var x = 30.0; x < kW; x += 80) {
    _petalRing(c, Offset(x, 720), 18, 8, 22, 9, const Color(0xFFFFEB3B));
    c.drawCircle(Offset(x, 720), 9, fill(const Color(0xFFE91E63)));
  }
  // Marigold garland.
  final g = Path()
    ..moveTo(0, 460)
    ..quadraticBezierTo(256, 520, 512, 460)
    ..quadraticBezierTo(768, 520, kW, 460);
  final m = g.computeMetrics().first;
  for (var t = 0.0; t <= 1.0; t += 0.012) {
    final pos = m.getTangentForOffset(m.length * t)!.position;
    c.drawCircle(pos, 12, fill(((t * 100).round()).isEven ? const Color(0xFFFFA000) : const Color(0xFFFF6F00)));
  }
  // Diyas.
  for (var k = 0; k < 5; k++) {
    _diya(c, Offset(140 + k * 190.0, 590 + (k.isEven ? 0 : 30)), 1.25);
  }
  vignette(c, 0.25);
}

void sceneLanterns(Canvas c) {
  sky(c, const [Color(0xFF0B1030), Color(0xFF1E2A6A), Color(0xFF3A3A8A)], const [0, 0.6, 1]);
  stars(c, 100, 21, maxY: 500);
  mountains(c, 640, 160, const [Color(0xFF1A1E4A), Color(0xFF0E1230)], 22, peaks: 4);
  c.drawRect(const Rect.fromLTWH(0, 640, kW, 130), vgrad(640, kH, const [Color(0xFF1C2460), Color(0xFF0A0E2A)]));
  final r = SeededRandom(23);
  // Floating sky lanterns.
  for (var i = 0; i < 26; i++) {
    final p = Offset(r.range(20, kW - 20), r.range(60, 600));
    final s = 0.4 + (p.dy / 600) * 0.9;
    c.drawCircle(p, 60 * s, fill(const Color(0x22FFB74D)));
    final body = Path()
      ..moveTo(p.dx - 24 * s, p.dy - 34 * s)
      ..lineTo(p.dx + 24 * s, p.dy - 34 * s)
      ..lineTo(p.dx + 18 * s, p.dy + 34 * s)
      ..lineTo(p.dx - 18 * s, p.dy + 34 * s)
      ..close();
    c.drawPath(
      body,
      vgrad(p.dy - 34 * s, p.dy + 34 * s, const [Color(0xFFFFE082), Color(0xFFFF8F00), Color(0xFFE65100)]),
    );
    c.drawCircle(p + Offset(0, 26 * s), 6 * s, fill(const Color(0xFFFFF8E1)));
  }
  // Reflections.
  for (var i = 0; i < 80; i++) {
    final p = Offset(r.range(0, kW), r.range(650, kH));
    c.drawLine(p, p + Offset(r.range(10, 30), 0), stroke(const Color(0x88FFB74D), 3));
  }
  // Paper lanterns hanging on top.
  c.drawLine(const Offset(0, 30), const Offset(kW, 50), stroke(const Color(0xFF5A3A22), 3));
  for (var k = 0; k < 6; k++) {
    final p = Offset(80 + k * 175.0, 110 + (k % 2) * 20.0);
    c.drawLine(Offset(p.dx, 36 + k * 3.0), p - const Offset(0, 50), stroke(const Color(0xFF5A3A22), 2));
    c.drawCircle(p, 110, fill(const Color(0x18FF5252)));
    ellipse(
      c,
      p,
      110,
      90,
      rad(p - const Offset(15, 15), 70, const [Color(0xFFFF8A80), Color(0xFFE53935), Color(0xFFA51A1A)]),
    );
    for (var j = -2; j <= 2; j++) {
      ellipse(c, p, (110 - j.abs() * 30).toDouble(), 90, stroke(const Color(0x55000000), 2));
    }
    c.drawRect(Rect.fromCenter(center: p - const Offset(0, 48), width: 44, height: 12), fill(const Color(0xFFFFC107)));
    c.drawRect(Rect.fromCenter(center: p + const Offset(0, 48), width: 44, height: 12), fill(const Color(0xFFFFC107)));
    c.drawLine(p + const Offset(0, 54), p + const Offset(0, 90), stroke(const Color(0xFFFFC107), 4));
  }
  vignette(c, 0.25);
}

void sceneFireworks(Canvas c) {
  sky(c, const [Color(0xFF050822), Color(0xFF151A4A), Color(0xFF2A2060)], const [0, 0.7, 1]);
  stars(c, 60, 31, maxY: 500, maxR: 1.6);
  final r = SeededRandom(32);
  const colors = [
    Color(0xFFFF5252),
    Color(0xFFFFD740),
    Color(0xFF69F0AE),
    Color(0xFF40C4FF),
    Color(0xFFE040FB),
    Color(0xFFFFAB40),
  ];
  for (var f = 0; f < 7; f++) {
    final o = Offset(r.range(100, kW - 100), r.range(80, 380));
    final rad0 = r.range(70, 150);
    final col = colors[f % colors.length];
    c.drawCircle(o, rad0 * 1.2, fill(withA(col, 0.1)));
    final n = 26 + r.nextInt(14);
    for (var k = 0; k < n; k++) {
      final a = k / n * math.pi * 2;
      final d = Offset(math.cos(a), math.sin(a));
      c.drawLine(o + d * rad0 * 0.25, o + d * rad0, stroke(withA(col, 0.85), 3));
      c.drawCircle(o + d * rad0, 4, fill(const Color(0xFFFFFFFF)));
      c.drawCircle(o + d * rad0 * 0.65, 2.5, fill(col));
    }
    c.drawCircle(o, 8, fill(const Color(0xFFFFFFFF)));
  }
  // City skyline silhouette.
  var x = -10.0;
  while (x < kW) {
    final w = r.range(50, 110);
    final h = r.range(80, 230);
    final rect = Rect.fromLTWH(x, 640 - h, w, h);
    c.drawRect(rect, fill(const Color(0xFF0C0E26)));
    windows(
      c,
      rect.deflate(6),
      (w / 20).floor(),
      (h / 24).floor(),
      const Color(0xFFFFD86B),
      const Color(0x00000000),
      r.nextUint32(),
      litChance: 0.3,
    );
    x += w + 4;
  }
  c.drawRect(const Rect.fromLTWH(0, 640, kW, 130), vgrad(640, kH, const [Color(0xFF151A4A), Color(0xFF050822)]));
  for (var i = 0; i < 120; i++) {
    final p = Offset(r.range(0, kW), r.range(650, kH));
    c.drawLine(p, p + Offset(r.range(8, 30), 0), stroke(withA(colors[r.nextInt(6)], 0.6), 3));
  }
  vignette(c, 0.25);
}

void sceneKites(Canvas c) {
  sky(c, const [Color(0xFF2E9BF0), Color(0xFF9AD8FF)]);
  cloud(c, const Offset(180, 120), 220);
  cloud(c, const Offset(720, 200), 180);
  final r = SeededRandom(41);
  const colors = [
    Color(0xFFF2475B),
    Color(0xFFFFC83A),
    Color(0xFF2EC46E),
    Color(0xFFA35CFF),
    Color(0xFFFF9A2E),
    Color(0xFFFF5C8A),
    Color(0xFF00BCD4),
  ];
  for (var k = 0; k < 9; k++) {
    final p = Offset(r.range(80, kW - 80), r.range(60, 420));
    final s = r.range(0.6, 1.3);
    final rot = r.range(-0.5, 0.5);
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(rot);
    final kite = Path()
      ..moveTo(0, -60 * s)
      ..lineTo(50 * s, 0)
      ..lineTo(0, 70 * s)
      ..lineTo(-50 * s, 0)
      ..close();
    c.drawPath(kite, fill(colors[k % colors.length]));
    c.drawPath(
      Path()
        ..moveTo(0, -60 * s)
        ..lineTo(50 * s, 0)
        ..lineTo(0, 0)
        ..close(),
      fill(colors[(k + 2) % colors.length]),
    );
    c.drawPath(
      Path()
        ..moveTo(0, 70 * s)
        ..lineTo(-50 * s, 0)
        ..lineTo(0, 0)
        ..close(),
      fill(colors[(k + 4) % colors.length]),
    );
    c.drawLine(Offset(0, -60 * s), Offset(0, 70 * s), stroke(const Color(0x66000000), 2));
    c.drawLine(Offset(-50 * s, 0), Offset(50 * s, 0), stroke(const Color(0x66000000), 2));
    final tail = Path()..moveTo(0, 70 * s);
    for (var t = 0; t < 4; t++) {
      tail.relativeQuadraticBezierTo(15 * s, 15 * s, 0, 30 * s);
      tail.relativeQuadraticBezierTo(-15 * s, 15 * s, 0, 30 * s);
    }
    c.drawPath(tail, stroke(colors[(k + 1) % colors.length], 3));
    c.restore();
    c.drawPath(
      Path()
        ..moveTo(p.dx, p.dy + 20)
        ..quadraticBezierTo(p.dx + 60, (p.dy + 700) / 2, 500 + (k - 4) * 30.0, 720),
      stroke(const Color(0x66FFFFFF), 1.5),
    );
  }
  // Rooftops (kite festival from terraces).
  const roofs = [Color(0xFFFFCC80), Color(0xFFFFAB91), Color(0xFFB39DDB), Color(0xFF80CBC4), Color(0xFFFFF59D)];
  var x = -10.0;
  var i = 0;
  while (x < kW) {
    final w = r.range(120, 180);
    final h = r.range(120, 200);
    final rect = Rect.fromLTWH(x, kH - h, w, h);
    c.drawRect(rect, fill(roofs[i % roofs.length]));
    c.drawRect(
      Rect.fromLTWH(rect.left, rect.top - 14, rect.width, 14),
      fill(Color.lerp(roofs[i % roofs.length], const Color(0xFF000000), 0.2)!),
    );
    for (var k = 0; k < (w / 40).floor(); k++) {
      c.drawRect(Rect.fromLTWH(rect.left + 14 + k * 40.0, rect.top + 30, 22, 30), fill(const Color(0xFF4A5A7A)));
    }
    x += w;
    i++;
  }
  vignette(c, 0.15);
}

void sceneMandala(Canvas c) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, kW, kH),
    rad(const Offset(512, 384), 640, const [Color(0xFF1E3A8A), Color(0xFF0B1240)]),
  );
  const o = Offset(512, 384);
  const palette = [
    Color(0xFFFFC83A),
    Color(0xFF33DDF0),
    Color(0xFFFF5C8A),
    Color(0xFF2EC46E),
    Color(0xFFA35CFF),
    Color(0xFFFF9A2E),
  ];
  for (var ring = 9; ring >= 1; ring--) {
    final radius = ring * 40.0;
    final n = 8 + ring * 2;
    final col = palette[ring % palette.length];
    _petalRing(c, o, radius, n, 46, 18 + ring * 0.6, col, offset: ring.isEven ? math.pi / n : 0);
    _dotRing(c, o, radius - 20, n, 4, const Color(0xFFFFFFFF));
    c.drawCircle(o, radius - 24, stroke(withA(col, 0.6), 2));
  }
  c.drawCircle(o, 22, fill(const Color(0xFFFFFFFF)));
  c.drawCircle(o, 12, fill(const Color(0xFFFF5C8A)));
  // Corner ornaments.
  for (final p in [const Offset(0, 0), const Offset(kW, 0), const Offset(0, kH), const Offset(kW, kH)]) {
    for (var k = 1; k <= 4; k++) {
      c.drawCircle(p, k * 40.0, stroke(withA(palette[k], 0.7), 6));
    }
    _dotRing(c, p, 180, 24, 6, const Color(0xFFFFC83A));
  }
}

void sceneHoli(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 0, kW, kH), fill(const Color(0xFFFFF8F0)));
  final r = SeededRandom(61);
  const colors = [
    Color(0xFFFF4081),
    Color(0xFFFFEB3B),
    Color(0xFF00E5FF),
    Color(0xFF76FF03),
    Color(0xFFAA00FF),
    Color(0xFFFF6D00),
    Color(0xFF2979FF),
  ];
  // Powder clouds.
  for (var i = 0; i < 18; i++) {
    final p = Offset(r.range(0, kW), r.range(0, kH));
    final rr = r.range(120, 260);
    final col = colors[i % colors.length];
    c.drawCircle(p, rr, rad(p, rr, [withA(col, 0.75), withA(col, 0.35), withA(col, 0.0)], const [0, 0.55, 1]));
  }
  // Splatter dots.
  for (var i = 0; i < 400; i++) {
    final p = Offset(r.range(0, kW), r.range(0, kH));
    c.drawCircle(p, r.range(2, 9), fill(withA(colors[r.nextInt(colors.length)], r.range(0.5, 0.95))));
  }
  // Bowls of colour powder.
  for (var k = 0; k < 5; k++) {
    final p = Offset(140 + k * 190.0, 650);
    final col = colors[k];
    ellipse(c, p + const Offset(0, 50), 180, 40, fill(const Color(0x33000000)));
    final bowl = Path()
      ..moveTo(p.dx - 85, p.dy)
      ..quadraticBezierTo(p.dx - 80, p.dy + 70, p.dx, p.dy + 72)
      ..quadraticBezierTo(p.dx + 80, p.dy + 70, p.dx + 85, p.dy)
      ..close();
    c.drawPath(bowl, vgrad(p.dy, p.dy + 72, const [Color(0xFFD7A86E), Color(0xFF8A5A2A)]));
    final heap = Path()
      ..moveTo(p.dx - 85, p.dy)
      ..quadraticBezierTo(p.dx, p.dy - 110, p.dx + 85, p.dy)
      ..close();
    c.drawPath(heap, rad(p - const Offset(15, 45), 90, [Color.lerp(col, const Color(0xFFFFFFFF), 0.35)!, col]));
    ellipse(c, p, 170, 20, fill(Color.lerp(col, const Color(0xFF000000), 0.15)!));
  }
}

void sceneShapes(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 0, kW, kH), fill(const Color(0xFFF7EBD9)));
  const palette = [
    Color(0xFFE63946),
    Color(0xFF1D3557),
    Color(0xFFF4A261),
    Color(0xFF2A9D8F),
    Color(0xFFE9C46A),
    Color(0xFF457B9D),
    Color(0xFFA8DADC),
  ];
  final r = SeededRandom(71);
  // Grid of geometric tiles.
  const cell = 128.0;
  for (var y = 0; y < 6; y++) {
    for (var x = 0; x < 8; x++) {
      final rect = Rect.fromLTWH(x * cell, y * cell, cell, cell);
      final bg = palette[r.nextInt(palette.length)];
      c.drawRect(rect, fill(bg));
      final fg = palette[r.nextInt(palette.length)];
      switch (r.nextInt(5)) {
        case 0:
          c.drawCircle(rect.center, cell * 0.36, fill(fg));
        case 1:
          c.drawArc(Rect.fromCircle(center: rect.bottomLeft, radius: cell), -math.pi / 2, math.pi / 2, true, fill(fg));
        case 2:
          c.drawPath(
            Path()
              ..moveTo(rect.left, rect.bottom)
              ..lineTo(rect.right, rect.bottom)
              ..lineTo(rect.right, rect.top)
              ..close(),
            fill(fg),
          );
        case 3:
          c.drawArc(Rect.fromCircle(center: rect.center, radius: cell / 2), 0, math.pi, true, fill(fg));
          c.drawCircle(rect.center - Offset(0, cell * 0.2), cell * 0.12, fill(palette[r.nextInt(palette.length)]));
        default:
          for (var k = 0; k < 4; k++) {
            c.drawRect(Rect.fromLTWH(rect.left, rect.top + k * cell / 4, cell, cell / 8), fill(fg));
          }
      }
    }
  }
  // Big overlay circle for a focal point.
  c.drawCircle(const Offset(512, 384), 170, fill(const Color(0xDDF7EBD9)));
  c.drawCircle(const Offset(512, 384), 130, fill(const Color(0xFFE63946)));
  c.drawCircle(const Offset(560, 340), 50, fill(const Color(0xFFE9C46A)));
}
