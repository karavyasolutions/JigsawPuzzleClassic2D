import 'dart:math' as math;
import 'dart:ui';

import '../core/utils/seeded_random.dart';
import 'art_kit.dart';

void _towers(
  Canvas c,
  double base,
  List<Color> colors,
  int seed, {
  bool night = false,
  double minH = 120,
  double maxH = 360,
}) {
  final r = SeededRandom(seed);
  var x = -20.0;
  var i = 0;
  while (x < kW) {
    final w = r.range(60, 130);
    final h = r.range(minH, maxH);
    final rect = Rect.fromLTWH(x, base - h, w, h);
    final col = colors[i % colors.length];
    c.drawRect(
      rect,
      lin(rect.topLeft, rect.topRight, [
        Color.lerp(col, const Color(0xFFFFFFFF), 0.12)!,
        col,
        Color.lerp(col, const Color(0xFF000000), 0.2)!,
      ]),
    );
    if (r.nextDouble() < 0.3) {
      c.drawPath(
        Path()
          ..moveTo(rect.left + w * 0.2, rect.top)
          ..lineTo(rect.center.dx, rect.top - h * 0.18)
          ..lineTo(rect.right - w * 0.2, rect.top)
          ..close(),
        fill(col),
      );
      c.drawLine(
        Offset(rect.center.dx, rect.top - h * 0.18),
        Offset(rect.center.dx, rect.top - h * 0.28),
        stroke(col, 4),
      );
    }
    windows(
      c,
      rect.deflate(8),
      (w / 20).floor(),
      (h / 24).floor(),
      night ? const Color(0xFFFFD86B) : const Color(0x55FFFFFF),
      night ? const Color(0x33000000) : const Color(0x22000000),
      r.nextUint32(),
      litChance: night ? 0.45 : 0.5,
    );
    x += w + r.range(0, 10);
    i++;
  }
}

void sceneNightCity(Canvas c) {
  sky(c, const [Color(0xFF0A0B2E), Color(0xFF2A1E6B), Color(0xFF6A3A8C)], const [0, 0.6, 1]);
  stars(c, 120, 1, maxY: 350);
  c.drawCircle(
    const Offset(820, 130),
    60,
    rad(const Offset(800, 110), 80, const [Color(0xFFFFFCEB), Color(0xFFE8DDB0)]),
  );
  c.drawCircle(const Offset(820, 130), 160, fill(const Color(0x14FFFCEB)));
  _towers(c, 560, const [Color(0xFF2B2A6B), Color(0xFF34307E)], 2, night: true, minH: 160, maxH: 330);
  _towers(
    c,
    600,
    const [Color(0xFF1C1B4E), Color(0xFF231F5C), Color(0xFF181640)],
    3,
    night: true,
    minH: 100,
    maxH: 420,
  );
  // Water reflection.
  c.drawRect(const Rect.fromLTWH(0, 600, kW, 170), vgrad(600, kH, const [Color(0xFF1A1850), Color(0xFF0A0A2A)]));
  final r = SeededRandom(4);
  for (var i = 0; i < 160; i++) {
    final x = r.range(0, kW);
    final y = r.range(610, kH);
    c.drawLine(
      Offset(x, y),
      Offset(x + r.range(10, 40), y),
      stroke(r.nextBool() ? const Color(0x88FFD86B) : const Color(0x55B07BFF), 3),
    );
  }
  // Bridge with lights.
  c.drawRect(const Rect.fromLTWH(0, 590, kW, 14), fill(const Color(0xFF3A3A6A)));
  for (var x = 20.0; x < kW; x += 50) {
    c.drawCircle(Offset(x, 590), 5, fill(const Color(0xFFFFE08A)));
    c.drawCircle(Offset(x, 590), 14, fill(const Color(0x33FFE08A)));
  }
  vignette(c, 0.25);
}

void sceneRiverCity(Canvas c) {
  sky(c, const [Color(0xFF6CC0F5), Color(0xFFD5F0FF)]);
  cloud(c, const Offset(200, 100), 220);
  cloud(c, const Offset(700, 140), 180);
  _towers(c, 470, const [Color(0xFF9DB8E0), Color(0xFFB5C9E8)], 11, minH: 150, maxH: 320);
  _towers(c, 500, const [Color(0xFF5B7DB8), Color(0xFF6E8FC8), Color(0xFF4A6AA4)], 12, minH: 100, maxH: 300);
  c.drawRect(const Rect.fromLTWH(0, 500, kW, 40), fill(const Color(0xFF6CC35A)));
  for (var i = 0; i < 12; i++) {
    tree(c, Offset(i * 90.0 + 20, 540), 80, leaf: i.isEven ? const Color(0xFF3FAE4A) : const Color(0xFF5CC25A));
  }
  c.drawRect(const Rect.fromLTWH(0, 540, kW, 230), vgrad(540, kH, const [Color(0xFF4FA3E0), Color(0xFF235F9E)]));
  waterLines(c, const Rect.fromLTWH(0, 550, kW, 210), 100, const Color(0x55FFFFFF), 13);
  // Suspension bridge.
  for (final x in [260.0, 760.0]) {
    c.drawRect(Rect.fromLTWH(x - 18, 300, 36, 300), vgrad(300, 600, const [Color(0xFFE53935), Color(0xFFA52222)]));
    c.drawRect(Rect.fromLTWH(x - 30, 380, 60, 14), fill(const Color(0xFFB71C1C)));
  }
  c.drawPath(
    Path()
      ..moveTo(-20, 520)
      ..quadraticBezierTo(130, 480, 260, 300)
      ..quadraticBezierTo(510, 560, 760, 300)
      ..quadraticBezierTo(890, 480, kW + 20, 520),
    stroke(const Color(0xFFC62828), 7),
  );
  for (var x = 0.0; x < kW; x += 30) {
    final t = ((x - 260) / 500).clamp(0.0, 1.0);
    double y;
    if (x < 260) {
      y = 520 - (x / 260) * 220;
    } else if (x > 760) {
      y = 300 + ((x - 760) / 264) * 220;
    } else {
      y = 300 + 4 * 130 * t * (1 - t);
    }
    c.drawLine(Offset(x, y), Offset(x, 540), stroke(const Color(0x99C62828), 2));
  }
  c.drawRect(const Rect.fromLTWH(0, 532, kW, 18), fill(const Color(0xFF8A2020)));
  // Boat.
  final boat = Path()
    ..moveTo(420, 650)
    ..lineTo(640, 650)
    ..lineTo(610, 690)
    ..lineTo(450, 690)
    ..close();
  c.drawPath(boat, fill(const Color(0xFFFFFFFF)));
  c.drawRect(const Rect.fromLTWH(470, 615, 110, 35), fill(const Color(0xFFFFC83A)));
  vignette(c, 0.18);
}

void scenePalace(Canvas c) {
  sky(c, const [Color(0xFFFF9E80), Color(0xFFFFD3A5), Color(0xFFFFF1D6)], const [0, 0.5, 1]);
  glowSun(c, const Offset(512, 330), 160, const Color(0xFFFFE8C0), const Color(0xFFFFD49A));
  birds(c, const Rect.fromLTWH(650, 80, 260, 120), 7, const Color(0xFF7A3A3A), 21);
  const ivory = Color(0xFFFFF8EC);
  const shade = Color(0xFFE8D6C0);
  // Minarets.
  for (final x in [140.0, 884.0]) {
    c.drawRect(Rect.fromLTWH(x - 20, 210, 40, 330), lin(Offset(x - 20, 0), Offset(x + 20, 0), const [ivory, shade]));
    for (var y = 270.0; y < 540; y += 90) {
      c.drawRect(Rect.fromLTWH(x - 28, y, 56, 10), fill(shade));
    }
    c.drawCircle(Offset(x, 205), 28, fill(ivory));
    c.drawLine(Offset(x, 177), Offset(x, 150), stroke(const Color(0xFFD4A537), 4));
  }
  // Main building.
  c.drawRect(
    const Rect.fromLTWH(250, 330, 524, 210),
    lin(const Offset(250, 0), const Offset(774, 0), const [ivory, ivory, shade]),
  );
  // Central arch.
  final arch = Path()
    ..moveTo(440, 540)
    ..lineTo(440, 410)
    ..quadraticBezierTo(440, 355, 512, 340)
    ..quadraticBezierTo(584, 355, 584, 410)
    ..lineTo(584, 540)
    ..close();
  c.drawPath(arch, vgrad(340, 540, const [Color(0xFFE6C9A8), Color(0xFFBF9670)]));
  for (final x in [300.0, 650.0]) {
    for (final y in [360.0, 450.0]) {
      final a = Path()
        ..moveTo(x, y + 70)
        ..lineTo(x, y + 25)
        ..quadraticBezierTo(x + 37, y, x + 74, y + 25)
        ..lineTo(x + 74, y + 70)
        ..close();
      c.drawPath(a, fill(const Color(0xFFD9BC9A)));
    }
  }
  // Big dome.
  final dome = Path()
    ..moveTo(390, 330)
    ..cubicTo(330, 230, 420, 140, 512, 100)
    ..cubicTo(604, 140, 694, 230, 634, 330)
    ..close();
  c.drawPath(dome, lin(const Offset(390, 0), const Offset(634, 0), const [ivory, ivory, shade]));
  c.drawRect(const Rect.fromLTWH(400, 320, 224, 20), fill(shade));
  c.drawLine(const Offset(512, 100), const Offset(512, 50), stroke(const Color(0xFFD4A537), 6));
  c.drawCircle(const Offset(512, 62), 8, fill(const Color(0xFFD4A537)));
  for (final x in [300.0, 724.0]) {
    c.drawPath(
      Path()
        ..moveTo(x - 40, 330)
        ..quadraticBezierTo(x - 40, 270, x, 250)
        ..quadraticBezierTo(x + 40, 270, x + 40, 330)
        ..close(),
      fill(ivory),
    );
  }
  // Garden and reflecting pool.
  c.drawRect(const Rect.fromLTWH(0, 540, kW, 230), vgrad(540, kH, const [Color(0xFF7CC163), Color(0xFF4E9A44)]));
  final pool = Path()
    ..moveTo(470, 540)
    ..lineTo(554, 540)
    ..lineTo(700, kH)
    ..lineTo(324, kH)
    ..close();
  c.drawPath(pool, vgrad(540, kH, const [Color(0xFF9AD5F5), Color(0xFF4A9AD6)]));
  c.save();
  c.clipPath(pool);
  waterLines(c, const Rect.fromLTWH(320, 550, 380, 220), 40, const Color(0x66FFFFFF), 22);
  c.restore();
  for (var k = 0; k < 6; k++) {
    final t = k / 5;
    final y = 560 + t * 190;
    final dx = 60 + t * 220;
    for (final s in [-1.0, 1.0]) {
      final p = Offset(512 + s * dx, y);
      pine(c, p, 50 + t * 90, const Color(0xFF2E7D4F));
    }
  }
  flowers(c, const Rect.fromLTWH(0, 600, 280, 160), 20, const [Color(0xFFFF6F91), Color(0xFFFFE15A)], 23, size: 9);
  flowers(c, const Rect.fromLTWH(744, 600, 280, 160), 20, const [Color(0xFFFF6F91), Color(0xFFFFE15A)], 24, size: 9);
  vignette(c, 0.18);
}

void sceneClockTower(Canvas c) {
  sky(c, const [Color(0xFF7FB6E8), Color(0xFFF2E3C8)]);
  cloud(c, const Offset(200, 120), 220);
  cloud(c, const Offset(820, 170), 200);
  // Old town houses.
  final r = SeededRandom(31);
  const cols = [Color(0xFFE8B86A), Color(0xFFD9785A), Color(0xFFF2D49B), Color(0xFFB8C98A), Color(0xFFE59A8A)];
  var x = -10.0;
  var i = 0;
  while (x < kW) {
    final w = r.range(110, 150);
    final h = r.range(170, 250);
    final rect = Rect.fromLTWH(x, 620 - h, w, h);
    c.drawRect(rect, fill(cols[i % cols.length]));
    c.drawPath(
      Path()
        ..moveTo(rect.left - 6, rect.top)
        ..lineTo(rect.center.dx, rect.top - 70)
        ..lineTo(rect.right + 6, rect.top)
        ..close(),
      fill(const Color(0xFF9A4A32)),
    );
    for (var row = 0; row < 3; row++) {
      for (var k = 0; k < 2; k++) {
        c.drawRect(
          Rect.fromLTWH(rect.left + 18 + k * (w / 2), rect.top + 25 + row * 60.0, 32, 40),
          fill(const Color(0xFF3F5A7A)),
        );
        c.drawRect(
          Rect.fromLTWH(rect.left + 14 + k * (w / 2), rect.top + 65 + row * 60.0, 40, 6),
          fill(const Color(0xFFFFFFFF)),
        );
      }
    }
    x += w;
    i++;
  }
  // Clock tower.
  const t = Rect.fromLTWH(430, 160, 164, 470);
  c.drawRect(t, lin(t.topLeft, t.topRight, const [Color(0xFFD8C0A0), Color(0xFFB89A78)]));
  for (var y = t.top + 30; y < t.bottom; y += 34) {
    c.drawLine(Offset(t.left, y), Offset(t.right, y), stroke(const Color(0x33000000), 2));
  }
  c.drawPath(
    Path()
      ..moveTo(t.left - 20, t.top)
      ..lineTo(t.center.dx, t.top - 150)
      ..lineTo(t.right + 20, t.top)
      ..close(),
    vgrad(t.top - 150, t.top, const [Color(0xFF3F7A6A), Color(0xFF2E5A50)]),
  );
  c.drawLine(Offset(t.center.dx, t.top - 150), Offset(t.center.dx, t.top - 190), stroke(const Color(0xFFD4A537), 5));
  const cc = Offset(512, 260);
  c.drawCircle(cc, 66, fill(const Color(0xFFD4A537)));
  c.drawCircle(cc, 58, fill(const Color(0xFFFFFBEF)));
  for (var k = 0; k < 12; k++) {
    final a = k / 12 * math.pi * 2;
    c.drawLine(
      cc + Offset(math.cos(a), math.sin(a)) * 46,
      cc + Offset(math.cos(a), math.sin(a)) * 54,
      stroke(const Color(0xFF2A2A30), k % 3 == 0 ? 5 : 2.5),
    );
  }
  c.drawLine(cc, cc + const Offset(0, -38), stroke(const Color(0xFF2A2A30), 5));
  c.drawLine(cc, cc + const Offset(26, 10), stroke(const Color(0xFF2A2A30), 5));
  c.drawRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTWH(t.center.dx - 30, t.bottom - 100, 60, 100),
      topLeft: const Radius.circular(30),
      topRight: const Radius.circular(30),
    ),
    fill(const Color(0xFF5A3A22)),
  );
  // Cobbled square.
  c.drawRect(const Rect.fromLTWH(0, 620, kW, 150), vgrad(620, kH, const [Color(0xFFC9B8A0), Color(0xFF9A8A74)]));
  for (var y = 630.0, row = 0; y < kH; y += 22, row++) {
    for (var xx = row.isEven ? 0.0 : 20.0; xx < kW; xx += 40) {
      ellipse(c, Offset(xx, y), 34, 16, stroke(const Color(0x33000000), 2));
    }
  }
  // Pigeons and balloons.
  for (final p in [const Offset(300, 700), const Offset(340, 715), const Offset(760, 705)]) {
    ellipse(c, p, 34, 20, fill(const Color(0xFF8A8FA0)));
    c.drawCircle(p + const Offset(-14, -10), 9, fill(const Color(0xFF8A8FA0)));
  }
  vignette(c, 0.18);
}

void scenePagoda(Canvas c) {
  sky(c, const [Color(0xFFFFC2D4), Color(0xFFFFE8EF)]);
  glowSun(c, const Offset(760, 180), 70, const Color(0xFFFF6F61), const Color(0xFFFFB3A0));
  mountains(c, 470, 200, const [Color(0xFFD7B8D8), Color(0xFFB896C0)], 41, peaks: 3, snow: const Color(0xFFFFFFFF));
  // Pagoda.
  const cx = 420.0;
  for (var k = 0; k < 5; k++) {
    final w = 300 - k * 45.0;
    final y = 560 - k * 80.0;
    c.drawRect(Rect.fromLTWH(cx - w * 0.38, y - 60, w * 0.76, 60), fill(const Color(0xFFC62828)));
    for (var j = 0; j < 3; j++) {
      c.drawRect(Rect.fromLTWH(cx - w * 0.3 + j * w * 0.22, y - 50, w * 0.12, 40), fill(const Color(0xFFFFE0B0)));
    }
    final roof = Path()
      ..moveTo(cx - w * 0.62, y - 50)
      ..quadraticBezierTo(cx - w * 0.4, y - 62, cx - w * 0.36, y - 88)
      ..lineTo(cx + w * 0.36, y - 88)
      ..quadraticBezierTo(cx + w * 0.4, y - 62, cx + w * 0.62, y - 50)
      ..close();
    c.drawPath(roof, vgrad(y - 88, y - 50, const [Color(0xFF3A3A4A), Color(0xFF1E1E2A)]));
  }
  c.drawLine(const Offset(cx, 160), const Offset(cx, 100), stroke(const Color(0xFFD4A537), 6));
  // Cherry blossom tree.
  final branch = Path()
    ..moveTo(1060, 780)
    ..quadraticBezierTo(840, 600, 780, 330)
    ..moveTo(860, 560)
    ..quadraticBezierTo(700, 460, 640, 380)
    ..moveTo(800, 400)
    ..quadraticBezierTo(900, 300, 1000, 260);
  c.drawPath(branch, stroke(const Color(0xFF5A3A3A), 26));
  final r = SeededRandom(42);
  for (var i = 0; i < 140; i++) {
    final p = Offset(r.range(600, 1060), r.range(220, 620));
    if ((p - const Offset(820, 420)).distance > 260) continue;
    c.drawCircle(
      p,
      r.range(16, 34),
      fill([const Color(0xFFFFB7CF), const Color(0xFFFF9EC0), const Color(0xFFFFD6E4)][r.nextInt(3)]),
    );
  }
  // Ground and pond.
  c.drawRect(const Rect.fromLTWH(0, 560, kW, 210), vgrad(560, kH, const [Color(0xFF8CCB6A), Color(0xFF5A9E4A)]));
  ellipse(c, const Offset(300, 680), 500, 120, vgrad(620, 740, const [Color(0xFF8FD3F5), Color(0xFF4A9AD6)]));
  for (var i = 0; i < 60; i++) {
    final p = Offset(r.range(0, kW), r.range(0, kH));
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(r.range(0, 6));
    ellipse(c, Offset.zero, 12, 7, fill(const Color(0xCCFFB7CF)));
    c.restore();
  }
  // Bridge.
  c.drawArc(const Rect.fromLTWH(120, 600, 360, 160), math.pi, math.pi, false, stroke(const Color(0xFFC62828), 16));
  vignette(c, 0.18);
}

void sceneWindmills(Canvas c) {
  sky(c, const [Color(0xFF5DB0F0), Color(0xFFD9F0FF)]);
  cloud(c, const Offset(240, 110), 240);
  cloud(c, const Offset(760, 150), 200);
  hills(c, 470, 20, const [Color(0xFF8FD070), Color(0xFF6CBF5A)], 51, freq: 0.5);
  void windmill(Offset b, double s, double angle) {
    final body = Path()
      ..moveTo(b.dx - 60 * s, b.dy)
      ..lineTo(b.dx - 38 * s, b.dy - 230 * s)
      ..lineTo(b.dx + 38 * s, b.dy - 230 * s)
      ..lineTo(b.dx + 60 * s, b.dy)
      ..close();
    c.drawPath(
      body,
      lin(Offset(b.dx - 60 * s, 0), Offset(b.dx + 60 * s, 0), const [Color(0xFF8A5A3A), Color(0xFF5A3A22)]),
    );
    c.drawPath(
      Path()
        ..moveTo(b.dx - 50 * s, b.dy - 225 * s)
        ..lineTo(b.dx, b.dy - 290 * s)
        ..lineTo(b.dx + 50 * s, b.dy - 225 * s)
        ..close(),
      fill(const Color(0xFF3A3A4A)),
    );
    c.drawRect(Rect.fromLTWH(b.dx - 16 * s, b.dy - 70 * s, 32 * s, 70 * s), fill(const Color(0xFF2E4A2E)));
    final hub = Offset(b.dx, b.dy - 240 * s);
    for (var k = 0; k < 4; k++) {
      c.save();
      c.translate(hub.dx, hub.dy);
      c.rotate(angle + k * math.pi / 2);
      c.drawRect(Rect.fromLTWH(-5 * s, 0, 10 * s, 170 * s), fill(const Color(0xFF4A3A2A)));
      final sail = Rect.fromLTWH(5 * s, 30 * s, 40 * s, 140 * s);
      c.drawRect(sail, fill(const Color(0xFFF7F2E8)));
      for (var y = sail.top; y < sail.bottom; y += 20 * s) {
        c.drawLine(Offset(sail.left, y), Offset(sail.right, y), stroke(const Color(0x55000000), 1.5));
      }
      c.restore();
    }
    c.drawCircle(hub, 10 * s, fill(const Color(0xFF2A2A2A)));
  }

  windmill(const Offset(200, 500), 0.8, 0.3);
  windmill(const Offset(760, 520), 1.1, 0.9);
  // Canal.
  c.drawRect(const Rect.fromLTWH(0, 520, kW, 60), vgrad(520, 580, const [Color(0xFF6CB8E8), Color(0xFF3A86C8)]));
  waterLines(c, const Rect.fromLTWH(0, 525, kW, 50), 30, const Color(0x77FFFFFF), 53);
  // Tulip stripes.
  const stripes = [Color(0xFFE53950), Color(0xFFFFC83A), Color(0xFFFF7AB6), Color(0xFFA35CFF), Color(0xFFFF8A2E)];
  for (var k = 0; k < 5; k++) {
    final y = 580.0 + k * 38;
    c.drawRect(Rect.fromLTWH(0, y, kW, 38), fill(k.isEven ? const Color(0xFF3E8E3E) : const Color(0xFF4FA048)));
    for (var x = 10.0; x < kW; x += 22 + k * 3) {
      c.drawCircle(Offset(x, y + 14), 8 + k * 1.5, fill(stripes[k]));
    }
  }
  vignette(c, 0.16);
}

void sceneHarbour(Canvas c) {
  sky(c, const [Color(0xFF79C3F2), Color(0xFFE9F7FF)]);
  cloud(c, const Offset(800, 100), 240);
  hills(c, 330, 60, const [Color(0xFF8ACB6E), Color(0xFF5FA855)], 61);
  // Colourful houses on the waterfront.
  const cols = [
    Color(0xFFE53935),
    Color(0xFFFFB300),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFFFF7043),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
  ];
  for (var i = 0; i < 9; i++) {
    final x = i * 115.0;
    final h = 200 + (i % 3) * 40.0;
    final rect = Rect.fromLTWH(x, 480 - h, 112, h);
    c.drawRect(rect, fill(cols[i % cols.length]));
    final gable = Path()..moveTo(rect.left, rect.top);
    for (var s = 0; s < 4; s++) {
      gable
        ..lineTo(rect.left + 14 + s * 14, rect.top - 18 - s * 16)
        ..lineTo(rect.left + 28 + s * 14, rect.top - 18 - s * 16);
    }
    gable
      ..lineTo(rect.right - 14, rect.top - 18)
      ..lineTo(rect.right, rect.top)
      ..close();
    c.drawPath(gable, fill(cols[i % cols.length]));
    for (var row = 0; row < (h / 60).floor(); row++) {
      for (var k = 0; k < 3; k++) {
        c.drawRect(
          Rect.fromLTWH(rect.left + 12 + k * 34.0, rect.top + 16 + row * 60.0, 22, 34),
          fill(const Color(0xFFFFFFFF)),
        );
        c.drawRect(
          Rect.fromLTWH(rect.left + 14 + k * 34.0, rect.top + 18 + row * 60.0, 18, 30),
          fill(const Color(0xFF2E4A6A)),
        );
      }
    }
  }
  c.drawRect(const Rect.fromLTWH(0, 480, kW, 26), fill(const Color(0xFF8A7A6A)));
  c.drawRect(const Rect.fromLTWH(0, 506, kW, 264), vgrad(506, kH, const [Color(0xFF3A9AD9), Color(0xFF1B5E9E)]));
  // Reflections.
  for (var i = 0; i < 9; i++) {
    c.drawRect(Rect.fromLTWH(i * 115.0 + 10, 510, 92, 120), fill(withA(cols[i % cols.length], 0.25)));
  }
  waterLines(c, const Rect.fromLTWH(0, 510, kW, 260), 120, const Color(0x55FFFFFF), 62);
  // Sailboats.
  for (final b in [const Offset(260, 650), const Offset(640, 700)]) {
    c.drawPath(
      Path()
        ..moveTo(b.dx - 90, b.dy)
        ..lineTo(b.dx + 90, b.dy)
        ..lineTo(b.dx + 60, b.dy + 40)
        ..lineTo(b.dx - 60, b.dy + 40)
        ..close(),
      fill(const Color(0xFFFFFFFF)),
    );
    c.drawLine(b, b - const Offset(0, 200), stroke(const Color(0xFF5A3A22), 6));
    c.drawPath(
      Path()
        ..moveTo(b.dx + 6, b.dy - 195)
        ..lineTo(b.dx + 90, b.dy - 20)
        ..lineTo(b.dx + 6, b.dy - 20)
        ..close(),
      vgrad(b.dy - 195, b.dy - 20, const [Color(0xFFFFFFFF), Color(0xFFDDE6F0)]),
    );
    c.drawPath(
      Path()
        ..moveTo(b.dx - 6, b.dy - 160)
        ..lineTo(b.dx - 70, b.dy - 20)
        ..lineTo(b.dx - 6, b.dy - 20)
        ..close(),
      fill(const Color(0xFFF2475B)),
    );
  }
  birds(c, const Rect.fromLTWH(300, 80, 360, 120), 8, const Color(0xFF34495E), 63);
  vignette(c, 0.18);
}

void sceneHillTown(Canvas c) {
  sky(c, const [Color(0xFF2E3B8C), Color(0xFFFF8A65), Color(0xFFFFD59A)], const [0, 0.6, 1]);
  glowSun(c, const Offset(200, 300), 70, const Color(0xFFFFD27A), const Color(0xFFFFE0A0));
  hills(c, 520, 160, const [Color(0xFF5E8F4A), Color(0xFF365E30)], 71, freq: 0.5);
  // Houses stacked on the hill.
  final r = SeededRandom(72);
  const cols = [
    Color(0xFFFFF3E0),
    Color(0xFFFFE0B2),
    Color(0xFFFFCCBC),
    Color(0xFFF8BBD0),
    Color(0xFFE1F5FE),
    Color(0xFFFFF9C4),
  ];
  for (var row = 0; row < 7; row++) {
    final y = 330 + row * 60.0;
    final half = 120 + row * 70.0;
    for (var x = 512 - half; x < 512 + half; x += r.range(60, 90)) {
      final w = r.range(50, 70);
      final h = r.range(50, 75);
      final rect = Rect.fromLTWH(x, y - h + 40, w, h);
      c.drawRect(rect, fill(cols[r.nextInt(cols.length)]));
      c.drawPath(
        Path()
          ..moveTo(rect.left - 5, rect.top)
          ..lineTo(rect.center.dx, rect.top - 24)
          ..lineTo(rect.right + 5, rect.top)
          ..close(),
        fill(const Color(0xFFC0503A)),
      );
      final lit = r.nextDouble() < 0.6;
      c.drawRect(
        Rect.fromLTWH(rect.left + w * 0.3, rect.top + h * 0.3, w * 0.35, h * 0.35),
        fill(lit ? const Color(0xFFFFD54F) : const Color(0xFF4A5A7A)),
      );
    }
  }
  // Church on top.
  c.drawRect(const Rect.fromLTWH(480, 220, 64, 110), fill(const Color(0xFFFFF8E8)));
  c.drawPath(
    Path()
      ..moveTo(472, 220)
      ..lineTo(512, 150)
      ..lineTo(552, 220)
      ..close(),
    fill(const Color(0xFF6A3A8C)),
  );
  c.drawCircle(const Offset(512, 255), 14, fill(const Color(0xFFFFD54F)));
  // Foreground vineyard rows.
  for (var k = 0; k < 6; k++) {
    final y = 650.0 + k * 22;
    c.drawLine(Offset(0, y), Offset(kW, y - 10), stroke(const Color(0xFF2E5E28), 10));
    for (var x = 10.0; x < kW; x += 26) {
      c.drawCircle(Offset(x, y - 6 - x * 0.01), 7, fill(const Color(0xFF4E8E3A)));
    }
  }
  vignette(c, 0.2);
}
