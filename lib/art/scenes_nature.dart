import 'dart:math' as math;
import 'dart:ui';

import '../core/utils/seeded_random.dart';
import 'art_kit.dart';

void sceneMountains(Canvas c) {
  sky(c, const [Color(0xFF3F7FD6), Color(0xFF9CC9F2), Color(0xFFFFE2C2)], const [0, 0.6, 1]);
  glowSun(c, const Offset(780, 150), 45, const Color(0xFFFFF0B0), const Color(0xFFFFFFFF));
  cloud(c, const Offset(240, 120), 200, alpha: 0.8);
  mountains(c, 420, 330, const [Color(0xFF9FB2DA), Color(0xFF7A8FC4)], 1, peaks: 4, snow: const Color(0xFFFFFFFF));
  mountains(c, 450, 230, const [Color(0xFF5B7BB0), Color(0xFF3E5D92)], 2, peaks: 5, snow: const Color(0xFFEFF5FF));
  // Lake with reflection.
  c.save();
  c.clipRect(const Rect.fromLTWH(0, 450, kW, 320));
  c.translate(0, 900);
  c.scale(1, -1);
  mountains(c, 450, 230, const [Color(0xFF4E6FA8), Color(0xFF2E4D82)], 2, peaks: 5, snow: const Color(0xFFBFD3F0));
  c.restore();
  c.drawRect(const Rect.fromLTWH(0, 450, kW, 320), vgrad(450, kH, const [Color(0x664FA3E0), Color(0xCC1E4E8C)]));
  waterLines(c, const Rect.fromLTWH(0, 460, kW, 300), 90, const Color(0x55FFFFFF), 3);
  // Shore with pines.
  final shore = Path()
    ..moveTo(0, 620)
    ..quadraticBezierTo(200, 580, 380, 640)
    ..lineTo(380, kH)
    ..lineTo(0, kH)
    ..close();
  c.drawPath(shore, vgrad(580, kH, const [Color(0xFF4E9E44), Color(0xFF2E6E30)]));
  for (var i = 0; i < 6; i++) {
    pine(c, Offset(20 + i * 60.0, 680 + (i % 2) * 30.0), 200 + (i % 3) * 40.0, const Color(0xFF1F5E33));
  }
  for (var i = 0; i < 4; i++) {
    pine(c, Offset(850 + i * 55.0, 520 + (i % 2) * 14.0), 140, const Color(0xFF285E3A));
  }
  // Canoe.
  final canoe = Path()
    ..moveTo(560, 640)
    ..quadraticBezierTo(640, 680, 760, 640)
    ..lineTo(740, 655)
    ..quadraticBezierTo(650, 690, 580, 655)
    ..close();
  c.drawPath(canoe, fill(const Color(0xFFE53935)));
  vignette(c, 0.2);
}

void sceneRiver(Canvas c) {
  sky(c, const [Color(0xFF7CC8FF), Color(0xFFE6F7FF)]);
  cloud(c, const Offset(300, 110), 240);
  cloud(c, const Offset(780, 90), 180);
  mountains(c, 340, 160, const [Color(0xFFA0C4E8), Color(0xFF86AEDB)], 11, peaks: 5);
  hills(c, 380, 60, const [Color(0xFF9AD27A), Color(0xFF6DBB5A)], 12);
  hills(c, 470, 50, const [Color(0xFF6CC35A), Color(0xFF3E9A3E)], 13);
  // River (perspective).
  final river = Path()
    ..moveTo(470, 400)
    ..cubicTo(520, 450, 400, 500, 360, 560)
    ..cubicTo(300, 650, 180, 700, 120, kH)
    ..lineTo(760, kH)
    ..cubicTo(640, 680, 560, 620, 560, 560)
    ..cubicTo(560, 500, 520, 440, 500, 400)
    ..close();
  c.drawPath(river, vgrad(400, kH, const [Color(0xFF9FD8FF), Color(0xFF3C8DD8)]));
  c.save();
  c.clipPath(river);
  waterLines(c, const Rect.fromLTWH(100, 420, 700, 350), 90, const Color(0x88FFFFFF), 14);
  c.restore();
  for (var i = 0; i < 6; i++) {
    tree(c, Offset(60 + i * 60.0, 470 + i * 10.0), 140 + i * 10.0, leaf: const Color(0xFF3E9C48));
  }
  for (var i = 0; i < 5; i++) {
    tree(c, Offset(700 + i * 70.0, 480 + i * 12.0), 150 + i * 12.0, leaf: const Color(0xFF52B04F));
  }
  grass(c, const Rect.fromLTWH(0, 600, 300, 170), 250, const [Color(0xFF3F9440), Color(0xFF58B04A)], 15, h: 34);
  grass(c, const Rect.fromLTWH(720, 600, 304, 170), 250, const [Color(0xFF3F9440), Color(0xFF58B04A)], 16, h: 34);
  flowers(
    c,
    const Rect.fromLTWH(760, 640, 260, 120),
    18,
    const [Color(0xFFFFE15A), Color(0xFFFF6F91), Color(0xFFFFFFFF)],
    17,
    size: 10,
  );
  // Stepping stones.
  for (final p in [const Offset(330, 700), const Offset(420, 690), const Offset(510, 700), const Offset(600, 690)]) {
    ellipse(c, p, 70, 28, vgrad(p.dy - 14, p.dy + 14, const [Color(0xFFCFCFD6), Color(0xFF8A8A96)]));
  }
  // Ducks.
  for (final p in [const Offset(470, 560), const Offset(520, 585)]) {
    ellipse(c, p, 50, 26, fill(const Color(0xFFFFFFFF)));
    c.drawCircle(p + const Offset(-20, -18), 13, fill(const Color(0xFFFFFFFF)));
    c.drawPath(
      Path()
        ..moveTo(p.dx - 32, p.dy - 20)
        ..lineTo(p.dx - 44, p.dy - 16)
        ..lineTo(p.dx - 32, p.dy - 13)
        ..close(),
      fill(const Color(0xFFFF9A2E)),
    );
  }
  vignette(c, 0.18);
}

void sceneTulips(Canvas c) {
  sky(c, const [Color(0xFF8ECFFF), Color(0xFFE4F5FF)]);
  cloud(c, const Offset(200, 110), 200);
  cloud(c, const Offset(720, 80), 240);
  hills(c, 330, 30, const [Color(0xFF9FD483), Color(0xFF7CC163)], 21);
  // Windmill silhouette far.
  c.drawPath(
    Path()
      ..moveTo(820, 330)
      ..lineTo(835, 230)
      ..lineTo(865, 230)
      ..lineTo(880, 330)
      ..close(),
    fill(const Color(0xFF9A7A6A)),
  );
  for (var k = 0; k < 4; k++) {
    c.save();
    c.translate(850, 230);
    c.rotate(0.4 + k * math.pi / 2);
    c.drawRect(const Rect.fromLTWH(-6, -90, 12, 90), fill(const Color(0xFFF2EEE8)));
    c.restore();
  }
  // Rows of tulips in perspective.
  const rowColors = [
    Color(0xFFE53950),
    Color(0xFFFFC83A),
    Color(0xFFFF7AB6),
    Color(0xFFA35CFF),
    Color(0xFFFF8A2E),
    Color(0xFFFFFFFF),
  ];
  for (var row = 0; row < 10; row++) {
    final t = row / 9;
    final y = 340 + math.pow(t, 1.6).toDouble() * 430;
    final h = 10 + t * 80;
    c.drawRect(
      Rect.fromLTWH(0, y - h * 0.3, kW, h * 0.8),
      fill(Color.lerp(const Color(0xFF6DBE5A), const Color(0xFF2E7D32), t)!),
    );
    final n = (40 - t * 28).round();
    final r = SeededRandom(row + 30);
    for (var k = 0; k < n; k++) {
      final x = (k + 0.5) / n * kW + r.range(-6, 6);
      final color = rowColors[row % rowColors.length];
      c.drawLine(Offset(x, y), Offset(x, y - h * 0.8), stroke(const Color(0xFF2E7D32), 1 + t * 5));
      final head = Path()
        ..moveTo(x - h * 0.22, y - h * 0.8)
        ..lineTo(x - h * 0.22, y - h * 1.15)
        ..lineTo(x - h * 0.1, y - h * 1.02)
        ..lineTo(x, y - h * 1.2)
        ..lineTo(x + h * 0.1, y - h * 1.02)
        ..lineTo(x + h * 0.22, y - h * 1.15)
        ..lineTo(x + h * 0.22, y - h * 0.8)
        ..quadraticBezierTo(x, y - h * 0.6, x - h * 0.22, y - h * 0.8)
        ..close();
      c.drawPath(
        head,
        lin(Offset(x - h * 0.2, 0), Offset(x + h * 0.2, 0), [Color.lerp(color, const Color(0xFFFFFFFF), 0.3)!, color]),
      );
    }
  }
  vignette(c, 0.16);
}

void sceneBeach(Canvas c) {
  sky(c, const [Color(0xFF3B2A7A), Color(0xFFE0558A), Color(0xFFFFA54F), Color(0xFFFFE08A)], const [0, 0.35, 0.7, 1]);
  glowSun(c, const Offset(512, 430), 90, const Color(0xFFFFD27A), const Color(0xFFFFC46B));
  cloud(c, const Offset(220, 170), 260, color: const Color(0xFFFFB3C6), alpha: 0.8);
  cloud(c, const Offset(800, 120), 200, color: const Color(0xFFFFC0A8), alpha: 0.8);
  c.drawRect(const Rect.fromLTWH(0, 430, kW, 200), vgrad(430, 630, const [Color(0xFFFF8A5B), Color(0xFF7B3F8C)]));
  for (var k = 0; k < 14; k++) {
    final w = 260 - k * 16.0;
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(512, 445 + k * 12.0), width: w, height: 5),
        const Radius.circular(3),
      ),
      fill(const Color(0x88FFE08A)),
    );
  }
  waterLines(c, const Rect.fromLTWH(0, 440, kW, 180), 70, const Color(0x44FFFFFF), 31);
  // Sand.
  final sand = Path()
    ..moveTo(0, 600)
    ..quadraticBezierTo(500, 560, kW, 620)
    ..lineTo(kW, kH)
    ..lineTo(0, kH)
    ..close();
  c.drawPath(sand, vgrad(560, kH, const [Color(0xFFF7C88A), Color(0xFFD99A5B)]));
  c.drawPath(
    Path()
      ..moveTo(0, 600)
      ..quadraticBezierTo(500, 560, kW, 620),
    stroke(const Color(0xCCFFFFFF), 6),
  );
  // Palm tree.
  final trunk = Path()
    ..moveTo(160, kH)
    ..quadraticBezierTo(150, 450, 300, 230)
    ..lineTo(320, 240)
    ..quadraticBezierTo(190, 460, 210, kH)
    ..close();
  c.drawPath(trunk, lin(const Offset(160, 0), const Offset(210, 0), const [Color(0xFF6B3F22), Color(0xFF3A2212)]));
  for (var k = 0; k < 7; k++) {
    final a = -math.pi + k * 0.5;
    final leaf = Path()
      ..moveTo(310, 235)
      ..quadraticBezierTo(
        310 + math.cos(a - 0.2) * 150,
        235 + math.sin(a - 0.2) * 150 - 40,
        310 + math.cos(a) * 240,
        235 + math.sin(a) * 160 + 40,
      )
      ..quadraticBezierTo(310 + math.cos(a + 0.2) * 140, 235 + math.sin(a + 0.2) * 120, 310, 235)
      ..close();
    c.drawPath(leaf, fill(const Color(0xFF1E3A2A)));
  }
  // Shells and starfish.
  for (final p in [const Offset(650, 690), const Offset(820, 720), const Offset(480, 730)]) {
    for (var k = 0; k < 5; k++) {
      final a = -math.pi / 2 + k * math.pi * 2 / 5;
      c.drawLine(p, p + Offset(math.cos(a), math.sin(a)) * 26, stroke(const Color(0xFFFF6F61), 14));
    }
  }
  birds(c, const Rect.fromLTWH(600, 200, 300, 120), 6, const Color(0xFF3A1E3F), 32);
  vignette(c, 0.2);
}

void sceneForest(Canvas c) {
  sky(c, const [Color(0xFFBFE3D0), Color(0xFFF3F8E4)]);
  glowSun(c, const Offset(512, 180), 60, const Color(0xFFFFFBE0), const Color(0xFFFFFFFF));
  // Layers of pines with mist.
  const layers = [Color(0xFF9CC8B2), Color(0xFF6FA88F), Color(0xFF3E7D62), Color(0xFF1F5440)];
  for (var l = 0; l < layers.length; l++) {
    final r = SeededRandom(40 + l);
    final base = 420.0 + l * 90;
    for (var x = -30.0; x < kW + 40; x += r.range(40, 80) - l * 6) {
      pine(c, Offset(x, base + r.range(-10, 20)), 200 + l * 70 + r.range(-30, 30), layers[l]);
    }
    c.drawRect(
      Rect.fromLTWH(0, base - 60, kW, 120),
      vgrad(base - 60, base + 60, const [Color(0x00FFFFFF), Color(0x55FFFFFF), Color(0x00FFFFFF)]),
    );
  }
  // Sun rays.
  for (var k = 0; k < 7; k++) {
    final a = math.pi / 2 + (k - 3) * 0.18;
    final p = Path()
      ..moveTo(512, 180)
      ..lineTo(512 + math.cos(a - 0.04) * 900, 180 + math.sin(a - 0.04) * 900)
      ..lineTo(512 + math.cos(a + 0.04) * 900, 180 + math.sin(a + 0.04) * 900)
      ..close();
    c.drawPath(p, fill(const Color(0x1AFFFFE0)));
  }
  c.drawRect(const Rect.fromLTWH(0, 700, kW, 70), vgrad(700, kH, const [Color(0xFF2E5E3A), Color(0xFF1C3E26)]));
  // Deer silhouette.
  const d = Offset(640, 650);
  ellipse(c, d, 150, 70, fill(const Color(0xFF8A5A3A)));
  for (final x in [-55.0, -35.0, 40.0, 60.0]) {
    c.drawLine(d + Offset(x, 20), d + Offset(x, 90), stroke(const Color(0xFF7A4A2E), 10));
  }
  c.drawLine(d + const Offset(60, -10), d + const Offset(90, -70), stroke(const Color(0xFF8A5A3A), 26));
  ellipse(c, d + const Offset(105, -80), 60, 34, fill(const Color(0xFF8A5A3A)));
  for (final s in [-1.0, 1.0]) {
    c.drawPath(
      Path()
        ..moveTo(d.dx + 95, d.dy - 95)
        ..lineTo(d.dx + 85 + s * 20, d.dy - 140)
        ..moveTo(d.dx + 88 + s * 12, d.dy - 120)
        ..lineTo(d.dx + 70 + s * 26, d.dy - 130),
      stroke(const Color(0xFF5A3A22), 5),
    );
  }
  for (var k = 0; k < 6; k++) {
    c.drawCircle(d + Offset(-40 + k * 18.0, -10 + (k % 2) * 12.0), 5, fill(const Color(0xCCFFFFFF)));
  }
  final r = SeededRandom(49);
  for (var i = 0; i < 40; i++) {
    c.drawCircle(Offset(r.range(0, kW), r.range(300, 760)), r.range(2, 5), fill(const Color(0x88FFFFE0)));
  }
  vignette(c, 0.22);
}

void sceneWaterfall(Canvas c) {
  sky(c, const [Color(0xFF6FC3F0), Color(0xFFD8F1FF)]);
  cloud(c, const Offset(820, 90), 220);
  // Cliffs.
  final left = Path()
    ..moveTo(0, 120)
    ..lineTo(380, 160)
    ..lineTo(400, 560)
    ..lineTo(0, 620)
    ..close();
  final right = Path()
    ..moveTo(kW, 140)
    ..lineTo(620, 170)
    ..lineTo(600, 560)
    ..lineTo(kW, 620)
    ..close();
  for (final p in [left, right]) {
    c.drawPath(p, vgrad(120, 620, const [Color(0xFF8C7A6A), Color(0xFF5A4A3E)]));
  }
  final r = SeededRandom(51);
  for (var i = 0; i < 60; i++) {
    final p = Offset(r.nextBool() ? r.range(0, 380) : r.range(620, kW), r.range(160, 580));
    ellipse(c, p, r.range(30, 80), r.range(10, 24), fill(const Color(0x22000000)));
  }
  for (var i = 0; i < 26; i++) {
    final p = Offset(r.nextBool() ? r.range(0, 380) : r.range(620, kW), r.range(120, 200));
    c.drawCircle(p, r.range(30, 60), ball(p, 50, const Color(0xFF4CAF50)));
  }
  // Falling water.
  c.drawRect(
    const Rect.fromLTWH(380, 150, 240, 440),
    lin(const Offset(380, 0), const Offset(620, 0), const [
      Color(0xFF9ED9FF),
      Color(0xFFFFFFFF),
      Color(0xFF7CC4F5),
      Color(0xFFE6F7FF),
    ]),
  );
  for (var i = 0; i < 40; i++) {
    final x = r.range(385, 615);
    c.drawLine(
      Offset(x, r.range(150, 300)),
      Offset(x, r.range(350, 590)),
      stroke(const Color(0x88FFFFFF), r.range(2, 6)),
    );
  }
  // Pool.
  c.drawRect(const Rect.fromLTWH(0, 560, kW, 210), vgrad(560, kH, const [Color(0xFF4FB3E8), Color(0xFF1F6FAF)]));
  waterLines(c, const Rect.fromLTWH(0, 600, kW, 160), 80, const Color(0x66FFFFFF), 52);
  for (var i = 0; i < 20; i++) {
    c.drawCircle(Offset(r.range(360, 640), r.range(550, 610)), r.range(18, 40), fill(const Color(0xCCFFFFFF)));
  }
  // Rainbow.
  const rainbow = [
    Color(0x55FF0000),
    Color(0x55FF9900),
    Color(0x55FFFF00),
    Color(0x5500CC00),
    Color(0x550066FF),
    Color(0x558800FF),
  ];
  for (var k = 0; k < rainbow.length; k++) {
    c.drawArc(
      Rect.fromCircle(center: const Offset(512, 640), radius: 420 - k * 14.0),
      math.pi * 1.1,
      math.pi * 0.8,
      false,
      stroke(rainbow[k], 14, cap: StrokeCap.butt),
    );
  }
  // Rocks and ferns.
  for (final p in [const Offset(120, 700), const Offset(880, 710), const Offset(260, 740)]) {
    ellipse(c, p, 180, 80, vgrad(p.dy - 40, p.dy + 40, const [Color(0xFF9A9AA6), Color(0xFF5A5A66)]));
  }
  vignette(c, 0.2);
}

void sceneDesert(Canvas c) {
  sky(c, const [Color(0xFF16134A), Color(0xFF4A2D7A), Color(0xFFE07A5F), Color(0xFFFFC27A)], const [0, 0.35, 0.75, 1]);
  stars(c, 90, 61, maxY: 300);
  c.drawCircle(const Offset(820, 160), 46, fill(const Color(0xFFFFF4D6)));
  c.drawCircle(const Offset(840, 148), 40, fill(const Color(0xFF2C2260)));
  // Dunes.
  hills(c, 480, 50, const [Color(0xFFE8A060), Color(0xFFC0703A)], 62, freq: 0.6);
  hills(c, 560, 60, const [Color(0xFFF2B470), Color(0xFFD08040)], 63, freq: 0.7);
  hills(c, 660, 50, const [Color(0xFFFFC98A), Color(0xFFE09A50)], 64, freq: 0.5);
  final r = SeededRandom(65);
  for (var i = 0; i < 50; i++) {
    final p = Offset(r.range(0, kW), r.range(580, kH));
    c.drawLine(p, p + Offset(r.range(30, 90), r.range(-4, 4)), stroke(const Color(0x33803A10), 2));
  }
  // Camels caravan silhouettes.
  void camel(Offset p, double s) {
    final col = fill(const Color(0xFF3A1E30));
    ellipse(c, p, 120 * s, 50 * s, col);
    c.drawCircle(p + Offset(-15 * s, -25 * s), 26 * s, col);
    c.drawLine(p + Offset(50 * s, -5 * s), p + Offset(80 * s, -50 * s), stroke(const Color(0xFF3A1E30), 14 * s));
    ellipse(c, p + Offset(92 * s, -52 * s), 34 * s, 18 * s, col);
    for (final x in [-40.0, -25.0, 25.0, 40.0]) {
      c.drawLine(p + Offset(x * s, 10 * s), p + Offset(x * s, 70 * s), stroke(const Color(0xFF3A1E30), 7 * s));
    }
  }

  camel(const Offset(380, 470), 0.7);
  camel(const Offset(480, 465), 0.7);
  camel(const Offset(580, 470), 0.7);
  // Cactus.
  void cactus(Offset b, double s) {
    final p = fill(const Color(0xFF2E7D4F));
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(b.dx - 22 * s, b.dy - 220 * s, 44 * s, 220 * s), Radius.circular(22 * s)),
      p,
    );
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(b.dx - 80 * s, b.dy - 150 * s, 30 * s, 90 * s), Radius.circular(15 * s)),
      p,
    );
    c.drawRect(Rect.fromLTWH(b.dx - 70 * s, b.dy - 80 * s, 50 * s, 22 * s), p);
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(b.dx + 50 * s, b.dy - 180 * s, 30 * s, 100 * s), Radius.circular(15 * s)),
      p,
    );
    c.drawRect(Rect.fromLTWH(b.dx + 20 * s, b.dy - 100 * s, 50 * s, 22 * s), p);
    for (var k = 0; k < 6; k++) {
      c.drawLine(
        Offset(b.dx - 8 * s + k % 2 * 16 * s, b.dy - 200 * s + k * 30 * s),
        Offset(b.dx - 8 * s + k % 2 * 16 * s, b.dy - 186 * s + k * 30 * s),
        stroke(const Color(0xFF1E5E3A), 3),
      );
    }
    flower(c, Offset(b.dx, b.dy - 222 * s), 14 * s, const Color(0xFFFF5C8A));
  }

  cactus(const Offset(160, 720), 1.2);
  cactus(const Offset(880, 700), 0.9);
  vignette(c, 0.25);
}

void sceneAurora(Canvas c) {
  sky(c, const [Color(0xFF050A24), Color(0xFF0D2148), Color(0xFF1A3D5E)], const [0, 0.6, 1]);
  stars(c, 200, 71, maxY: 560);
  // Aurora curtains.
  final r = SeededRandom(72);
  for (var band = 0; band < 3; band++) {
    final colors = [
      [const Color(0x0033FFB0), const Color(0x8833FFB0), const Color(0x0033FFB0)],
      [const Color(0x0066E0FF), const Color(0x6666E0FF), const Color(0x0066E0FF)],
      [const Color(0x00B06BFF), const Color(0x55B06BFF), const Color(0x00B06BFF)],
    ][band];
    final p1 = r.range(0, 6);
    for (var x = 0.0; x < kW; x += 6) {
      final y = 200 + band * 50 + 70 * math.sin(x / 160 + p1) + 30 * math.sin(x / 60 + band);
      final h = 160 + 60 * math.sin(x / 90 + p1 * 2);
      c.drawRect(Rect.fromLTWH(x, y - h, 7, h), vgrad(y - h, y, colors));
    }
  }
  mountains(c, 560, 200, const [Color(0xFF1C2D4E), Color(0xFF0E1A33)], 73, peaks: 5, snow: const Color(0xFFB8CCE8));
  c.drawRect(const Rect.fromLTWH(0, 560, kW, 210), vgrad(560, kH, const [Color(0xFFD8E6F5), Color(0xFF9DB6D6)]));
  for (var i = 0; i < 12; i++) {
    pine(c, Offset(i * 90.0 + 10, 640 + (i % 3) * 30.0), 160 + (i % 4) * 30.0, const Color(0xFF0E2A2A));
  }
  // Cabin.
  const cb = Rect.fromLTWH(560, 590, 160, 100);
  c.drawRect(cb, fill(const Color(0xFF6B3F22)));
  c.drawPath(
    Path()
      ..moveTo(cb.left - 20, cb.top)
      ..lineTo(cb.center.dx, cb.top - 70)
      ..lineTo(cb.right + 20, cb.top)
      ..close(),
    fill(const Color(0xFFF2F6FB)),
  );
  c.drawRect(Rect.fromLTWH(cb.left + 30, cb.top + 30, 40, 34), fill(const Color(0xFFFFD26B)));
  c.drawRect(Rect.fromLTWH(cb.left + 95, cb.top + 40, 34, 60), fill(const Color(0xFF3A2212)));
  c.drawCircle(Offset(cb.left + 50, cb.top + 47), 60, fill(const Color(0x22FFD26B)));
  vignette(c, 0.25);
}
