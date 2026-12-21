import 'dart:math' as math;
import 'dart:ui';

import '../core/utils/seeded_random.dart';
import 'art_kit.dart';

void _wallDots(Canvas c, List<Color> bg, Color dot, int seed, {double bottom = 520}) {
  c.drawRect(Rect.fromLTWH(0, 0, kW, bottom), vgrad(0, bottom, bg));
  for (var y = 30.0, row = 0; y < bottom; y += 60, row++) {
    for (var x = row.isEven ? 30.0 : 60.0; x < kW; x += 60) {
      c.drawCircle(Offset(x, y), 7, fill(dot));
    }
  }
}

void _leaf(Canvas c, Offset p, double len, double angle, {Color color = const Color(0xFF3FAE4A)}) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(angle);
  final path = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(len * 0.5, -len * 0.35, len, 0)
    ..quadraticBezierTo(len * 0.5, len * 0.35, 0, 0)
    ..close();
  c.drawPath(
    path,
    lin(Offset(0, -len * 0.3), Offset(0, len * 0.3), [Color.lerp(color, const Color(0xFFFFFFFF), 0.25)!, color]),
  );
  c.drawLine(Offset.zero, Offset(len * 0.9, 0), stroke(withA(const Color(0xFF1E5E25), 0.6), 2.5));
  c.restore();
}

void _apple(Canvas c, Offset p, double r, Color color) {
  groundShadow(c, p + Offset(0, r * 0.95), r * 2.2, r * 0.4, 0.3);
  final body = Path()
    ..moveTo(p.dx, p.dy - r * 0.7)
    ..cubicTo(p.dx + r * 0.6, p.dy - r * 1.1, p.dx + r * 1.15, p.dy - r * 0.6, p.dx + r * 1.0, p.dy + r * 0.2)
    ..cubicTo(p.dx + r * 0.9, p.dy + r * 0.85, p.dx + r * 0.45, p.dy + r * 1.05, p.dx, p.dy + r * 0.9)
    ..cubicTo(p.dx - r * 0.45, p.dy + r * 1.05, p.dx - r * 0.9, p.dy + r * 0.85, p.dx - r * 1.0, p.dy + r * 0.2)
    ..cubicTo(p.dx - r * 1.15, p.dy - r * 0.6, p.dx - r * 0.6, p.dy - r * 1.1, p.dx, p.dy - r * 0.7)
    ..close();
  c.drawPath(body, ball(p, r, color));
  highlight(c, p, r);
  c.drawLine(p - Offset(0, r * 0.65), p - Offset(-r * 0.12, r * 1.05), stroke(const Color(0xFF6B4226), r * 0.09));
  _leaf(c, p - Offset(-r * 0.08, r * 0.95), r * 0.6, -0.5);
}

void sceneApples(Canvas c) {
  _wallDots(c, const [Color(0xFFFFF1C9), Color(0xFFFFE0A3)], const Color(0x22E0A040), 1);
  // Window with garden.
  const win = Rect.fromLTWH(620, 70, 300, 240);
  c.drawRRect(RRect.fromRectAndRadius(win.inflate(14), const Radius.circular(10)), fill(const Color(0xFFFFFFFF)));
  c.drawRect(win, vgrad(win.top, win.bottom, const [Color(0xFF8ED0FF), Color(0xFFD5F0FF)]));
  c.save();
  c.clipRect(win);
  tree(c, const Offset(700, 330), 220);
  tree(c, const Offset(860, 340), 180, leaf: const Color(0xFF5CB85C));
  c.restore();
  c.drawLine(Offset(win.center.dx, win.top), Offset(win.center.dx, win.bottom), stroke(const Color(0xFFFFFFFF), 10));
  c.drawLine(Offset(win.left, win.center.dy), Offset(win.right, win.center.dy), stroke(const Color(0xFFFFFFFF), 10));
  // Jug with flowers.
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(120, 300, 130, 220), const Radius.circular(40)),
    lin(const Offset(120, 0), const Offset(250, 0), const [Color(0xFF7FB3F5), Color(0xFF3E6FC2)]),
  );
  for (var i = 0; i < 7; i++) {
    final a = -math.pi / 2 + (i - 3) * 0.28;
    final tip = const Offset(185, 300) + Offset(math.cos(a), math.sin(a)) * 150;
    c.drawLine(const Offset(185, 310), tip, stroke(const Color(0xFF3E8E3E), 5));
    flower(c, tip, 26, [const Color(0xFFFF6F91), const Color(0xFFFFFFFF), const Color(0xFFFFC145)][i % 3]);
  }
  tableCloth(c, const Rect.fromLTWH(0, 520, kW, 248), const Color(0xFFFFFFFF), const Color(0xFFE94B5A), 48);
  c.drawRect(const Rect.fromLTWH(0, 520, kW, 248), vgrad(520, kH, const [Color(0x33000000), Color(0x00000000)]));
  _apple(c, const Offset(360, 560), 120, const Color(0xFFE5262E));
  _apple(c, const Offset(610, 590), 110, const Color(0xFF8BC83F));
  _apple(c, const Offset(820, 600), 95, const Color(0xFFF2463A));
  // Half apple.
  const hp = Offset(170, 650);
  ellipse(c, hp, 190, 160, fill(const Color(0xFFD62A30)));
  ellipse(c, hp, 172, 142, vgrad(hp.dy - 70, hp.dy + 70, const [Color(0xFFFFF8DC), Color(0xFFF3E3A8)]));
  for (final o in [const Offset(-18, 0), const Offset(18, 0)]) {
    c.save();
    c.translate(hp.dx + o.dx, hp.dy);
    c.rotate(o.dx > 0 ? 0.4 : -0.4);
    ellipse(c, Offset.zero, 14, 24, fill(const Color(0xFF5A3520)));
    c.restore();
  }
  vignette(c, 0.2);
}

void _mango(Canvas c, Offset p, double r, double angle) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(angle);
  groundShadow(c, Offset(0, r * 0.7), r * 2.2, r * 0.4, 0.25);
  final body = Path()
    ..moveTo(-r * 1.1, 0)
    ..cubicTo(-r * 1.1, -r * 0.9, r * 0.6, -r * 1.0, r * 1.15, -r * 0.2)
    ..cubicTo(r * 1.4, r * 0.4, r * 0.6, r * 0.85, -r * 0.2, r * 0.8)
    ..cubicTo(-r * 0.8, r * 0.75, -r * 1.1, r * 0.4, -r * 1.1, 0)
    ..close();
  c.drawPath(
    body,
    lin(
      Offset(-r, -r),
      Offset(r, r),
      const [Color(0xFF7BC043), Color(0xFFFFD23F), Color(0xFFFF8C2B), Color(0xFFE5452B)],
      const [0, 0.35, 0.7, 1],
    ),
  );
  c.drawPath(body, rad(Offset(-r * 0.3, -r * 0.4), r * 1.2, const [Color(0x55FFFFFF), Color(0x00FFFFFF)]));
  c.drawLine(Offset(-r * 1.08, -r * 0.05), Offset(-r * 1.3, -r * 0.2), stroke(const Color(0xFF6B4226), r * 0.08));
  c.restore();
}

void sceneMangoes(Canvas c) {
  sky(c, const [Color(0xFF1FA59A), Color(0xFF7ED8C3)]);
  final r = SeededRandom(11);
  for (var i = 0; i < 30; i++) {
    _leaf(
      c,
      Offset(r.range(0, kW), r.range(0, 420)),
      r.range(80, 160),
      r.range(0, math.pi * 2),
      color: [const Color(0xFF1B7F5A), const Color(0xFF2BA36F), const Color(0xFF168A6B)][r.nextInt(3)],
    );
  }
  woodPlanks(c, const Rect.fromLTWH(0, 470, kW, 300), const Color(0xFFB7793F), 12);
  // Basket.
  const bc = Offset(512, 560);
  final basket = Path()
    ..moveTo(bc.dx - 300, bc.dy - 40)
    ..lineTo(bc.dx + 300, bc.dy - 40)
    ..lineTo(bc.dx + 240, bc.dy + 170)
    ..lineTo(bc.dx - 240, bc.dy + 170)
    ..close();
  _mango(c, const Offset(400, 430), 100, -0.3);
  _mango(c, const Offset(600, 420), 105, 0.4);
  _mango(c, const Offset(500, 380), 95, 0.1);
  _mango(c, const Offset(300, 490), 90, 0.2);
  _mango(c, const Offset(720, 480), 92, -0.2);
  c.drawPath(basket, vgrad(bc.dy - 40, bc.dy + 170, const [Color(0xFFE0A050), Color(0xFF9A5A22)]));
  c.save();
  c.clipPath(basket);
  for (var y = bc.dy - 40; y < bc.dy + 180; y += 26) {
    for (var x = bc.dx - 320; x < bc.dx + 320; x += 44) {
      final off = ((y - bc.dy) / 26).round().isEven ? 0.0 : 22.0;
      ellipse(c, Offset(x + off, y + 13), 40, 22, fill(const Color(0x33FFFFFF)));
      ellipse(c, Offset(x + off, y + 15), 40, 18, stroke(const Color(0x55603010), 2));
    }
  }
  c.restore();
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: bc - const Offset(0, 40), width: 640, height: 34),
      const Radius.circular(17),
    ),
    vgrad(bc.dy - 57, bc.dy - 23, const [Color(0xFFE9B060), Color(0xFFA0602A)]),
  );
  _mango(c, const Offset(140, 680), 80, -0.6);
  // Cut mango cheek with cubes.
  const cp = Offset(880, 680);
  ellipse(c, cp, 200, 130, fill(const Color(0xFF7BC043)));
  ellipse(c, cp, 180, 112, fill(const Color(0xFFFFB627)));
  c.save();
  c.clipPath(Path()..addOval(Rect.fromCenter(center: cp, width: 180, height: 112)));
  for (var k = -4; k <= 4; k++) {
    c.drawLine(cp + Offset(k * 26.0 - 60, -60), cp + Offset(k * 26.0 + 60, 60), stroke(const Color(0xFFE08A12), 3));
    c.drawLine(cp + Offset(k * 26.0 + 60, -60), cp + Offset(k * 26.0 - 60, 60), stroke(const Color(0xFFE08A12), 3));
  }
  c.restore();
  vignette(c, 0.22);
}

void _grapeBunch(Canvas c, Offset top, double r, Color color, int seed) {
  final rows = [4, 5, 4, 4, 3, 2, 1];
  for (var row = 0; row < rows.length; row++) {
    final n = rows[row];
    for (var k = 0; k < n; k++) {
      final p = top + Offset((k - (n - 1) / 2) * r * 1.6, row * r * 1.35);
      c.drawCircle(p + Offset(r * 0.1, r * 0.15), r, fill(const Color(0x33000000)));
      c.drawCircle(p, r, ball(p, r, color));
      c.drawCircle(p - Offset(r * 0.35, r * 0.35), r * 0.22, fill(const Color(0x99FFFFFF)));
    }
  }
  c.drawLine(top - Offset(0, r * 1.2), top - Offset(-r * 0.4, r * 2.4), stroke(const Color(0xFF6B4A2A), r * 0.3));
}

void _vineLeaf(Canvas c, Offset p, double s, double angle, Color color) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(angle);
  for (final o in [
    Offset(0, -s * 0.5),
    Offset(-s * 0.45, -s * 0.15),
    Offset(s * 0.45, -s * 0.15),
    Offset(-s * 0.25, s * 0.3),
    Offset(s * 0.25, s * 0.3),
  ]) {
    c.drawCircle(o, s * 0.38, fill(color));
  }
  for (var k = 0; k < 5; k++) {
    final a = -math.pi / 2 + (k - 2) * 0.7;
    c.drawLine(
      Offset(0, s * 0.3),
      Offset(math.cos(a), math.sin(a)) * s * 0.7,
      stroke(withA(const Color(0xFF1E5E25), 0.5), 2.5),
    );
  }
  c.restore();
}

void sceneGrapes(Canvas c) {
  sky(c, const [Color(0xFFE9D8FF), Color(0xFFC8A8F0)]);
  for (var i = 0; i < 9; i++) {
    c.drawRect(Rect.fromLTWH(i * 120.0, 0, 60, kH), fill(const Color(0x14FFFFFF)));
  }
  // Pergola beam.
  c.drawRect(const Rect.fromLTWH(0, 40, kW, 40), vgrad(40, 80, const [Color(0xFFA0703F), Color(0xFF6E4520)]));
  final vine = Path()
    ..moveTo(0, 90)
    ..cubicTo(200, 140, 300, 60, 520, 110)
    ..cubicTo(700, 150, 820, 70, kW, 120);
  c.drawPath(vine, stroke(const Color(0xFF6B4A2A), 12));
  final r = SeededRandom(21);
  for (var i = 0; i < 14; i++) {
    _vineLeaf(
      c,
      Offset(i * 78.0 + r.range(-20, 20), 120 + r.range(-30, 40)),
      r.range(60, 90),
      r.range(-0.8, 0.8),
      [const Color(0xFF4CAF50), const Color(0xFF7CC352), const Color(0xFF2E8B3E)][i % 3],
    );
  }
  for (var i = 0; i < 6; i++) {
    final s = Offset(80 + i * 170.0, 170);
    final p = Path()..moveTo(s.dx, s.dy);
    for (var k = 0; k < 3; k++) {
      p.relativeQuadraticBezierTo(14, 10, 0, 22);
      p.relativeQuadraticBezierTo(-14, 10, 0, 22);
    }
    c.drawPath(p, stroke(const Color(0xFF5E9E3A), 3));
  }
  _grapeBunch(c, const Offset(300, 220), 34, const Color(0xFF6A2C91), 1);
  _grapeBunch(c, const Offset(560, 250), 32, const Color(0xFF8BC34A), 2);
  _grapeBunch(c, const Offset(800, 210), 34, const Color(0xFF8E2D5A), 3);
  woodPlanks(c, const Rect.fromLTWH(0, 640, kW, 130), const Color(0xFF9C6A3A), 22);
  _grapeBunch(c, const Offset(150, 600), 22, const Color(0xFF6A2C91), 4);
  vignette(c, 0.2);
}

void _banana(Canvas c, Offset p, double len, double angle) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(angle);
  final w = len * 0.22;
  final b = Path()
    ..moveTo(0, 0)
    ..quadraticBezierTo(len * 0.5, len * 0.42, len, 0)
    ..quadraticBezierTo(len * 0.5, len * 0.42 - w * 1.6, 0, 0)
    ..close();
  c.drawPath(
    b,
    lin(Offset(0, len * 0.05), Offset(0, len * 0.3), const [Color(0xFFFFF07A), Color(0xFFFFD21F), Color(0xFFE0A800)]),
  );
  c.drawPath(
    Path()
      ..moveTo(len * 0.1, len * 0.06)
      ..quadraticBezierTo(len * 0.5, len * 0.3, len * 0.9, len * 0.04),
    stroke(const Color(0x66B07A00), 3),
  );
  c.drawCircle(Offset(len, 0), w * 0.18, fill(const Color(0xFF4A3420)));
  c.drawLine(Offset.zero, Offset(-len * 0.08, -len * 0.04), stroke(const Color(0xFF7A9A2A), w * 0.4));
  c.restore();
}

void sceneBananas(Canvas c) {
  sky(c, const [Color(0xFF3FA9F5), Color(0xFF8FD3FF)]);
  for (var i = -10; i < 20; i++) {
    c.drawLine(
      Offset(i * 80.0, 0),
      Offset(i * 80.0 + 400, kH),
      stroke(const Color(0x18FFFFFF), 30, cap: StrokeCap.butt),
    );
  }
  // Palm leaves top corners.
  for (final base in [const Offset(-20, -20), const Offset(kW + 20, -20)]) {
    for (var k = 0; k < 6; k++) {
      final a = (base.dx < 0 ? 0.2 : math.pi - 1.4) + k * 0.24;
      _leaf(c, base, 260, a, color: const Color(0xFF2E9E4A));
    }
  }
  c.drawRect(const Rect.fromLTWH(0, 560, kW, 210), vgrad(560, kH, const [Color(0xFFF7D38A), Color(0xFFE3A95A)]));
  // Plate.
  ellipse(c, const Offset(512, 600), 720, 170, fill(const Color(0x33000000)));
  ellipse(c, const Offset(512, 585), 700, 160, vgrad(505, 665, const [Color(0xFFFFFFFF), Color(0xFFD9E4EC)]));
  ellipse(c, const Offset(512, 585), 560, 110, fill(const Color(0xFFEFF4F8)));
  for (var k = 0; k < 5; k++) {
    _banana(c, Offset(300 + k * 12.0, 470 - k * 14.0), 420, 0.05 - k * 0.07);
  }
  for (var k = 0; k < 3; k++) {
    _banana(c, Offset(560 + k * 10.0, 330 + k * 30.0), 300, 0.35 + k * 0.1);
  }
  // Peeled banana.
  const pb = Offset(180, 690);
  ellipse(c, pb + const Offset(70, -20), 180, 50, fill(const Color(0xFFFFF4D2)));
  for (var k = -1; k <= 1; k++) {
    _leaf(c, pb + const Offset(140, -18), 90, k * 0.5, color: const Color(0xFFFFD21F));
  }
  vignette(c, 0.2);
}

void _melonSlice(Canvas c, Offset p, double r, double angle) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(angle);
  final outer = Rect.fromCircle(center: Offset.zero, radius: r);
  c.drawArc(outer.shift(const Offset(6, 8)), 0.35, math.pi - 0.7, true, fill(const Color(0x33000000)));
  c.drawArc(outer, 0.35, math.pi - 0.7, true, fill(const Color(0xFF2E7D32)));
  c.drawArc(
    Rect.fromCircle(center: Offset.zero, radius: r * 0.93),
    0.35,
    math.pi - 0.7,
    true,
    fill(const Color(0xFFB9E68C)),
  );
  c.drawArc(
    Rect.fromCircle(center: Offset.zero, radius: r * 0.86),
    0.35,
    math.pi - 0.7,
    true,
    fill(const Color(0xFFFFF3D9)),
  );
  c.drawArc(
    Rect.fromCircle(center: Offset.zero, radius: r * 0.82),
    0.35,
    math.pi - 0.7,
    true,
    rad(Offset.zero, r, const [Color(0xFFFF4B5C), Color(0xFFF5223A)]),
  );
  for (var k = 0; k < 7; k++) {
    final a = 0.55 + k * 0.3;
    final q = Offset(math.cos(a), math.sin(a)) * r * (0.45 + (k % 2) * 0.15);
    c.save();
    c.translate(q.dx, q.dy);
    c.rotate(a);
    ellipse(c, Offset.zero, 16, 9, fill(const Color(0xFF2A1A14)));
    c.restore();
  }
  c.restore();
}

void sceneWatermelon(Canvas c) {
  tableCloth(c, const Rect.fromLTWH(0, 0, kW, kH), const Color(0xFFFFFFFF), const Color(0xFF4FA3E0), 64);
  c.drawRect(const Rect.fromLTWH(0, 0, kW, kH), fill(const Color(0x10002060)));
  // Whole melon.
  const m = Offset(270, 300);
  ellipse(c, m + const Offset(10, 140), 400, 60, fill(const Color(0x33000000)));
  ellipse(c, m, 380, 300, ball(m, 190, const Color(0xFF3A9A3A)));
  c.save();
  c.clipPath(Path()..addOval(Rect.fromCenter(center: m, width: 380, height: 300)));
  for (var k = -4; k <= 4; k++) {
    final p = Path()..moveTo(m.dx + k * 46.0, m.dy - 160);
    for (var y = -160.0; y < 160; y += 20) {
      p.lineTo(m.dx + k * 46.0 * math.cos(y / 220) + ((y ~/ 20).isEven ? 8 : -4), m.dy + y);
    }
    c.drawPath(p, stroke(const Color(0xFF1E5E22), 12));
  }
  c.restore();
  highlight(c, m, 160);
  _melonSlice(c, const Offset(700, 160), 200, 0.2);
  _melonSlice(c, const Offset(560, 470), 180, -0.3);
  _melonSlice(c, const Offset(820, 480), 170, 0.5);
  _melonSlice(c, const Offset(240, 640), 170, -0.1);
  // Glass of juice.
  final glass = Path()
    ..moveTo(470, 560)
    ..lineTo(490, 750)
    ..lineTo(590, 750)
    ..lineTo(610, 560)
    ..close();
  c.drawPath(glass, fill(const Color(0x66FFFFFF)));
  c.drawPath(
    Path()
      ..moveTo(476, 600)
      ..lineTo(490, 742)
      ..lineTo(590, 742)
      ..lineTo(604, 600)
      ..close(),
    vgrad(600, 742, const [Color(0xFFFF6B7A), Color(0xFFE02040)]),
  );
  c.drawLine(const Offset(560, 520), const Offset(540, 700), stroke(const Color(0xFFFFFFFF), 10));
  c.drawLine(const Offset(560, 520), const Offset(540, 700), stroke(const Color(0xFF4FA3E0), 4));
  vignette(c, 0.22);
}

void _strawberry(Canvas c, Offset p, double r, double angle) {
  c.save();
  c.translate(p.dx, p.dy);
  c.rotate(angle);
  final body = Path()
    ..moveTo(0, -r * 0.6)
    ..cubicTo(r * 0.9, -r * 0.9, r * 1.1, 0, r * 0.4, r * 0.8)
    ..quadraticBezierTo(0, r * 1.15, -r * 0.4, r * 0.8)
    ..cubicTo(-r * 1.1, 0, -r * 0.9, -r * 0.9, 0, -r * 0.6)
    ..close();
  c.drawPath(body, ball(Offset(0, -r * 0.1), r, const Color(0xFFE8213A)));
  final rnd = SeededRandom((p.dx * 7 + p.dy).round());
  for (var i = 0; i < 14; i++) {
    final q = Offset(rnd.range(-0.6, 0.6) * r, rnd.range(-0.45, 0.75) * r);
    if (!body.contains(q)) continue;
    ellipse(c, q, r * 0.07, r * 0.11, fill(const Color(0xFFFFE07A)));
  }
  for (var k = 0; k < 5; k++) {
    final a = math.pi + k * math.pi / 4;
    final leaf = Path()
      ..moveTo(0, -r * 0.62)
      ..lineTo(math.cos(a - 0.15) * r * 0.5, -r * 0.62 + math.sin(a - 0.15).abs() * -r * 0.1 + r * 0.12)
      ..lineTo(math.cos(a) * r * 0.62, -r * 0.62 + r * 0.22 * (k.isEven ? 1 : 0.6))
      ..close();
    c.drawPath(leaf, fill(const Color(0xFF3FAE4A)));
  }
  c.drawLine(Offset(0, -r * 0.6), Offset(r * 0.08, -r * 0.9), stroke(const Color(0xFF3F8E3A), r * 0.08));
  c.restore();
}

void sceneStrawberries(Canvas c) {
  sky(c, const [Color(0xFFFFD6E0), Color(0xFFFFB3C6)]);
  for (var y = 20.0; y < kH; y += 70) {
    for (var x = 20.0; x < kW; x += 70) {
      final p = Path()
        ..moveTo(x, y + 8)
        ..cubicTo(x - 14, y - 6, x - 6, y - 16, x, y - 6)
        ..cubicTo(x + 6, y - 16, x + 14, y - 6, x, y + 8);
      c.drawPath(p, fill(const Color(0x22FF4F7A)));
    }
  }
  woodPlanks(c, const Rect.fromLTWH(0, 560, kW, 210), const Color(0xFFF2D7B5), 31);
  // Bowl.
  const b = Offset(512, 520);
  final r = SeededRandom(32);
  for (var i = 0; i < 16; i++) {
    _strawberry(c, b + Offset(r.range(-230, 230), r.range(-160, -10)), r.range(52, 70), r.range(-0.6, 0.6));
  }
  ellipse(c, b + const Offset(0, 210), 520, 60, fill(const Color(0x33000000)));
  final bowl = Path()
    ..moveTo(b.dx - 300, b.dy - 20)
    ..quadraticBezierTo(b.dx - 280, b.dy + 200, b.dx, b.dy + 210)
    ..quadraticBezierTo(b.dx + 280, b.dy + 200, b.dx + 300, b.dy - 20)
    ..close();
  c.drawPath(
    bowl,
    lin(Offset(b.dx - 300, 0), Offset(b.dx + 300, 0), const [Color(0xFFFFFFFF), Color(0xFFDCE6F0), Color(0xFFB6C6D8)]),
  );
  ellipse(c, b - const Offset(0, 20), 600, 50, fill(const Color(0xFFE9F0F7)));
  for (var k = 0; k < 7; k++) {
    c.drawCircle(b + Offset(-210 + k * 70.0, 90), 18, fill(const Color(0xFF7FB3F5)));
  }
  _strawberry(c, const Offset(140, 660), 64, 0.4);
  _strawberry(c, const Offset(880, 670), 70, -0.3);
  _leaf(c, const Offset(760, 700), 90, -0.3);
  vignette(c, 0.2);
}

void _orangeHalf(Canvas c, Offset p, double r, Color peel, Color flesh) {
  c.drawCircle(p + Offset(r * 0.08, r * 0.12), r, fill(const Color(0x33000000)));
  c.drawCircle(p, r, fill(peel));
  c.drawCircle(p, r * 0.9, fill(const Color(0xFFFFF4D6)));
  for (var k = 0; k < 10; k++) {
    final a0 = k / 10 * math.pi * 2 + 0.04;
    c.drawArc(
      Rect.fromCircle(center: p, radius: r * 0.84),
      a0,
      math.pi * 2 / 10 - 0.08,
      true,
      rad(p, r, [Color.lerp(flesh, const Color(0xFFFFFFFF), 0.3)!, flesh]),
    );
  }
  c.drawCircle(p, r * 0.1, fill(const Color(0xFFFFF4D6)));
}

void sceneCitrus(Canvas c) {
  sky(c, const [Color(0xFF2E5BBA), Color(0xFF5C8FE6)]);
  final r = SeededRandom(41);
  for (var i = 0; i < 18; i++) {
    _leaf(
      c,
      Offset(r.range(0, kW), r.range(0, kH)),
      r.range(90, 140),
      r.range(0, math.pi * 2),
      color: const Color(0xFF2E9E4A),
    );
  }
  final spots = [
    (const Offset(220, 220), 120.0, 0),
    (const Offset(500, 170), 100.0, 1),
    (const Offset(780, 250), 125.0, 2),
    (const Offset(340, 500), 115.0, 3),
    (const Offset(640, 480), 110.0, 0),
    (const Offset(900, 560), 95.0, 1),
    (const Offset(120, 600), 100.0, 2),
    (const Offset(500, 700), 90.0, 3),
  ];
  for (final (p, rr, kind) in spots) {
    switch (kind) {
      case 0:
        c.drawCircle(p, rr, ball(p, rr, const Color(0xFFFF9A1F)));
        for (var k = 0; k < 30; k++) {
          c.drawCircle(p + Offset(r.range(-0.7, 0.7), r.range(-0.7, 0.7)) * rr, 2, fill(const Color(0x22000000)));
        }
        highlight(c, p, rr);
        _leaf(c, p - Offset(0, rr * 0.95), rr * 0.6, -0.6);
      case 1:
        _orangeHalf(c, p, rr, const Color(0xFFFF9A1F), const Color(0xFFFF8A00));
      case 2:
        c.save();
        c.translate(p.dx, p.dy);
        c.rotate(0.4);
        final lemon = Path()
          ..moveTo(-rr * 1.2, 0)
          ..quadraticBezierTo(-rr * 0.9, -rr * 0.95, 0, -rr * 0.85)
          ..quadraticBezierTo(rr * 0.9, -rr * 0.95, rr * 1.2, 0)
          ..quadraticBezierTo(rr * 0.9, rr * 0.95, 0, rr * 0.85)
          ..quadraticBezierTo(-rr * 0.9, rr * 0.95, -rr * 1.2, 0)
          ..close();
        c.drawPath(lemon, ball(Offset.zero, rr, const Color(0xFFFFE03A)));
        highlight(c, Offset.zero, rr);
        c.restore();
      default:
        _orangeHalf(c, p, rr, const Color(0xFFFFD21F), const Color(0xFFFFE45C));
    }
  }
  vignette(c, 0.25);
}

void sceneFruitParty(Canvas c) {
  sky(c, const [Color(0xFFFFE8A3), Color(0xFFFFC56B)]);
  for (var i = 0; i < 14; i++) {
    final x = i * 80.0;
    c.drawPath(
      Path()
        ..moveTo(x, 0)
        ..lineTo(x + 40, 0)
        ..lineTo(x + 20, 50)
        ..close(),
      fill([const Color(0xFFFF5C8A), const Color(0xFF33DDF0), const Color(0xFF8E6CFF), const Color(0xFF2EC46E)][i % 4]),
    );
  }
  c.drawLine(const Offset(0, 2), const Offset(kW, 2), stroke(const Color(0xFF8A5A2A), 4));
  woodPlanks(c, const Rect.fromLTWH(0, 560, kW, 210), const Color(0xFFB0703A), 51);
  // Pineapple.
  const pp = Offset(230, 420);
  for (var k = 0; k < 7; k++) {
    _leaf(c, pp - const Offset(0, 140), 150, -math.pi / 2 + (k - 3) * 0.28, color: const Color(0xFF2E9E4A));
  }
  ellipse(c, pp, 220, 300, ball(pp, 150, const Color(0xFFF2B33A)));
  c.save();
  c.clipPath(Path()..addOval(Rect.fromCenter(center: pp, width: 220, height: 300)));
  for (var k = -8; k <= 8; k++) {
    c.drawLine(pp + Offset(k * 30.0 - 150, -150), pp + Offset(k * 30.0 + 150, 150), stroke(const Color(0xFFB0741A), 4));
    c.drawLine(pp + Offset(k * 30.0 + 150, -150), pp + Offset(k * 30.0 - 150, 150), stroke(const Color(0xFFB0741A), 4));
  }
  c.restore();
  // Pear.
  const pr = Offset(500, 470);
  final pear = Path()
    ..moveTo(pr.dx, pr.dy - 150)
    ..cubicTo(pr.dx + 50, pr.dy - 150, pr.dx + 40, pr.dy - 60, pr.dx + 90, pr.dy + 10)
    ..cubicTo(pr.dx + 140, pr.dy + 90, pr.dx + 80, pr.dy + 140, pr.dx, pr.dy + 140)
    ..cubicTo(pr.dx - 80, pr.dy + 140, pr.dx - 140, pr.dy + 90, pr.dx - 90, pr.dy + 10)
    ..cubicTo(pr.dx - 40, pr.dy - 60, pr.dx - 50, pr.dy - 150, pr.dx, pr.dy - 150)
    ..close();
  c.drawPath(pear, ball(pr + const Offset(0, 40), 130, const Color(0xFFB5D334)));
  c.drawLine(pr - const Offset(0, 145), pr - const Offset(-10, 185), stroke(const Color(0xFF6B4226), 8));
  // Cherries.
  for (final o in [const Offset(700, 560), const Offset(780, 575)]) {
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy - 40)
        ..quadraticBezierTo(o.dx + 10, o.dy - 180, 760, 380),
      stroke(const Color(0xFF4F7A2A), 6),
    );
    c.drawCircle(o, 46, ball(o, 46, const Color(0xFFC8102E)));
  }
  _leaf(c, const Offset(760, 380), 80, -0.4);
  // Kiwi slices.
  for (final k in [const Offset(880, 660), const Offset(640, 690)]) {
    c.drawCircle(k + const Offset(5, 8), 78, fill(const Color(0x33000000)));
    c.drawCircle(k, 78, fill(const Color(0xFF8A6A3A)));
    c.drawCircle(k, 70, rad(k, 70, const [Color(0xFFF4F7D0), Color(0xFF9BCB3C), Color(0xFF6FA82A)], const [0, 0.4, 1]));
    for (var s = 0; s < 18; s++) {
      final a = s / 18 * math.pi * 2;
      c.drawCircle(k + Offset(math.cos(a), math.sin(a)) * 32, 4, fill(const Color(0xFF1A1A10)));
    }
  }
  vignette(c, 0.2);
}
