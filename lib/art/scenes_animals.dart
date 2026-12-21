import 'dart:math' as math;
import 'dart:ui';

import '../core/utils/seeded_random.dart';
import 'art_kit.dart';

const _orange = Color(0xFFF2994A);
const _orangeDark = Color(0xFFC8641E);
const _cream = Color(0xFFFFF6E6);
const _pink = Color(0xFFFF8FAB);

void sceneCat(Canvas c) {
  sky(c, const [Color(0xFF8FD3FF), Color(0xFFCDEBFF), Color(0xFFFFE9B0)], const [0, 0.5, 1]);
  glowSun(c, const Offset(870, 120), 58, const Color(0xFFFFE066), const Color(0xFFFFF3B0));
  cloud(c, const Offset(210, 120), 230);
  cloud(c, const Offset(610, 80), 160);
  hills(c, 470, 40, const [Color(0xFFA8DB80), Color(0xFF79C460)], 3);
  // Picket fence.
  for (var x = -10.0; x < kW; x += 64) {
    final p = Path()
      ..moveTo(x, 560)
      ..lineTo(x, 440)
      ..lineTo(x + 20, 418)
      ..lineTo(x + 40, 440)
      ..lineTo(x + 40, 560)
      ..close();
    c.drawPath(p, vgrad(418, 560, const [Color(0xFFFFFFFF), Color(0xFFE6DCCF)]));
  }
  c.drawRect(const Rect.fromLTWH(0, 465, kW, 16), fill(const Color(0xFFF1E8DA)));
  c.drawRect(const Rect.fromLTWH(0, 520, kW, 16), fill(const Color(0xFFF1E8DA)));
  hills(c, 590, 22, const [Color(0xFF6CC35A), Color(0xFF3E9A3E)], 5);
  grass(c, const Rect.fromLTWH(0, 580, kW, 200), 650, const [
    Color(0xFF58B04A),
    Color(0xFF3F9440),
    Color(0xFF7BCB5E),
  ], 11);
  flowers(c, const Rect.fromLTWH(0, 610, kW, 150), 34, const [
    Color(0xFFFF6FA0),
    Color(0xFFFFFFFF),
    Color(0xFFB98CFF),
    Color(0xFFFF9F43),
  ], 12);

  // Tail.
  final tail = Path()
    ..moveTo(640, 690)
    ..cubicTo(760, 680, 800, 560, 730, 470);
  c.drawPath(tail, stroke(_orangeDark, 52));
  c.drawPath(tail, stroke(_orange, 44));
  groundShadow(c, const Offset(512, 750), 420, 60, 0.3);
  // Body.
  ellipse(
    c,
    const Offset(512, 610),
    340,
    310,
    rad(const Offset(470, 540), 260, const [Color(0xFFFFB46B), _orange, _orangeDark], const [0, 0.6, 1]),
  );
  ellipse(c, const Offset(512, 620), 150, 210, vgrad(520, 720, const [_cream, Color(0xFFF3E1C6)]));
  for (final x in [-130.0, 130.0]) {
    final stripe = Path()
      ..moveTo(512 + x, 560)
      ..quadraticBezierTo(512 + x * 0.7, 590, 512 + x * 0.85, 640);
    c.drawPath(stripe, stroke(_orangeDark, 14));
  }
  ellipse(c, const Offset(450, 742), 96, 52, fill(_cream));
  ellipse(c, const Offset(574, 742), 96, 52, fill(_cream));
  // Head.
  const h = Offset(512, 380);
  for (final s in [-1.0, 1.0]) {
    final ear = Path()
      ..moveTo(h.dx + s * 140, h.dy - 30)
      ..lineTo(h.dx + s * 130, h.dy - 205)
      ..lineTo(h.dx + s * 30, h.dy - 135)
      ..close();
    c.drawPath(ear, fill(_orange));
    final inner = Path()
      ..moveTo(h.dx + s * 120, h.dy - 60)
      ..lineTo(h.dx + s * 118, h.dy - 170)
      ..lineTo(h.dx + s * 55, h.dy - 125)
      ..close();
    c.drawPath(inner, fill(_pink));
  }
  c.drawCircle(
    h,
    155,
    rad(h - const Offset(50, 60), 220, const [Color(0xFFFFBE7A), _orange, _orangeDark], const [0, 0.55, 1]),
  );
  for (var i = -1; i <= 1; i++) {
    final s = Path()
      ..moveTo(h.dx + i * 34, h.dy - 150)
      ..quadraticBezierTo(h.dx + i * 28, h.dy - 110, h.dx + i * 20, h.dy - 90);
    c.drawPath(s, stroke(_orangeDark, 13));
  }
  for (final s in [-1.0, 1.0]) {
    for (var k = 0; k < 2; k++) {
      final p = Path()
        ..moveTo(h.dx + s * 155, h.dy + k * 34)
        ..quadraticBezierTo(h.dx + s * 120, h.dy + 8 + k * 34, h.dx + s * 105, h.dy + 22 + k * 34);
      c.drawPath(p, stroke(_orangeDark, 11));
    }
  }
  c.drawCircle(h + const Offset(-42, 70), 52, fill(_cream));
  c.drawCircle(h + const Offset(42, 70), 52, fill(_cream));
  c.drawCircle(h + const Offset(-85, 50), 26, fill(withA(_pink, 0.45)));
  c.drawCircle(h + const Offset(85, 50), 26, fill(withA(_pink, 0.45)));
  eye(c, h + const Offset(-58, -12), 34, const Color(0xFF55B046));
  eye(c, h + const Offset(58, -12), 34, const Color(0xFF55B046));
  final nose = Path()
    ..moveTo(h.dx - 17, h.dy + 34)
    ..lineTo(h.dx + 17, h.dy + 34)
    ..lineTo(h.dx, h.dy + 54)
    ..close();
  c.drawPath(nose, fill(const Color(0xFFE8637F)));
  final mouth = Path()
    ..moveTo(h.dx, h.dy + 54)
    ..quadraticBezierTo(h.dx - 4, h.dy + 78, h.dx - 26, h.dy + 76)
    ..moveTo(h.dx, h.dy + 54)
    ..quadraticBezierTo(h.dx + 4, h.dy + 78, h.dx + 26, h.dy + 76);
  c.drawPath(mouth, stroke(const Color(0xFF6B3B22), 4));
  for (final s in [-1.0, 1.0]) {
    for (var k = -1; k <= 1; k++) {
      c.drawLine(
        h + Offset(s * 70, 66 + k * 12),
        h + Offset(s * 190, 52 + k * 26),
        stroke(const Color(0xFF4A2B1A), 2.5),
      );
    }
  }
  // Butterfly.
  const b = Offset(820, 330);
  for (final s in [-1.0, 1.0]) {
    ellipse(c, b + Offset(s * 22, -12), 40, 46, fill(const Color(0xFF7C5CFF)));
    ellipse(c, b + Offset(s * 18, 18), 30, 32, fill(const Color(0xFFFF7AB6)));
    c.drawCircle(b + Offset(s * 24, -14), 8, fill(const Color(0xFFFFFFFF)));
  }
  ellipse(c, b, 8, 46, fill(const Color(0xFF2B2140)));
  vignette(c, 0.18);
}

void sceneDog(Canvas c) {
  sky(c, const [Color(0xFF5BB8F5), Color(0xFFBDE6FF)]);
  cloud(c, const Offset(250, 110), 260);
  cloud(c, const Offset(760, 160), 200);
  hills(c, 430, 50, const [Color(0xFF8BD170), Color(0xFF5FB450)], 21, freq: 0.8);
  tree(c, const Offset(150, 470), 260, leaf: const Color(0xFF3E9C48));
  tree(c, const Offset(900, 520), 380, leaf: const Color(0xFF4AAE4F));
  hills(c, 520, 25, const [Color(0xFF63BD52), Color(0xFF3C963A)], 22);
  // Path.
  final path = Path()
    ..moveTo(380, 520)
    ..quadraticBezierTo(300, 640, 120, kH)
    ..lineTo(520, kH)
    ..quadraticBezierTo(470, 620, 440, 520)
    ..close();
  c.drawPath(path, vgrad(520, kH, const [Color(0xFFE8D3A8), Color(0xFFCFB07C)]));
  grass(c, const Rect.fromLTWH(0, 520, kW, 260), 500, const [
    Color(0xFF4FA845),
    Color(0xFF3B8E3A),
    Color(0xFF79C65E),
  ], 23);
  flowers(c, const Rect.fromLTWH(560, 560, 460, 200), 22, const [Color(0xFFFFE15A), Color(0xFFFFFFFF)], 24, size: 10);

  const tan = Color(0xFFD99A5B);
  const tanDark = Color(0xFFA9683A);
  const brown = Color(0xFF5E3A24);
  groundShadow(c, const Offset(600, 735), 460, 60, 0.3);
  // Tail.
  final tail = Path()
    ..moveTo(740, 560)
    ..quadraticBezierTo(820, 520, 830, 420);
  c.drawPath(tail, stroke(tanDark, 34));
  c.drawCircle(const Offset(830, 420), 17, fill(const Color(0xFFFFFFFF)));
  // Body.
  ellipse(
    c,
    const Offset(610, 600),
    380,
    230,
    rad(const Offset(580, 540), 260, const [Color(0xFFF0B97E), tan, tanDark], const [0, 0.6, 1]),
  );
  ellipse(c, const Offset(660, 560), 190, 120, fill(brown));
  for (final x in [470.0, 560.0, 680.0, 760.0]) {
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 640, 56, 100), const Radius.circular(26)), fill(tan));
    ellipse(c, Offset(x + 28, 738), 70, 34, fill(const Color(0xFFFFFFFF)));
  }
  ellipse(c, const Offset(540, 640), 140, 120, fill(const Color(0xFFFFF8EE)));
  // Head.
  const h = Offset(420, 410);
  ellipse(c, h + const Offset(-112, 40), 86, 200, fill(brown));
  ellipse(c, h + const Offset(112, 40), 86, 200, fill(brown));
  c.drawCircle(h, 128, rad(h - const Offset(40, 50), 190, const [Color(0xFFF4C28D), tan, tanDark], const [0, 0.6, 1]));
  final blaze = Path()
    ..moveTo(h.dx - 14, h.dy - 128)
    ..quadraticBezierTo(h.dx - 30, h.dy - 20, h.dx - 70, h.dy + 60)
    ..lineTo(h.dx + 70, h.dy + 60)
    ..quadraticBezierTo(h.dx + 30, h.dy - 20, h.dx + 14, h.dy - 128)
    ..close();
  c.drawPath(blaze, fill(const Color(0xFFFFF8EE)));
  ellipse(c, h + const Offset(0, 70), 170, 112, fill(const Color(0xFFFFF8EE)));
  eye(c, h + const Offset(-50, -18), 24, const Color(0xFF6A3B1C));
  eye(c, h + const Offset(50, -18), 24, const Color(0xFF6A3B1C));
  ellipse(
    c,
    h + const Offset(0, 40),
    58,
    38,
    rad(h + const Offset(-8, 32), 40, const [Color(0xFF5A4A4A), Color(0xFF1A1414)]),
  );
  final mouth = Path()
    ..moveTo(h.dx, h.dy + 58)
    ..lineTo(h.dx, h.dy + 78)
    ..moveTo(h.dx - 36, h.dy + 78)
    ..quadraticBezierTo(h.dx, h.dy + 100, h.dx + 36, h.dy + 78);
  c.drawPath(mouth, stroke(const Color(0xFF2A1A14), 4));
  ellipse(
    c,
    h + const Offset(0, 106),
    46,
    56,
    vgrad(h.dy + 80, h.dy + 134, const [Color(0xFFFF7A90), Color(0xFFE0445F)]),
  );
  c.drawLine(h + const Offset(0, 86), h + const Offset(0, 122), stroke(const Color(0xFFC4304A), 3));
  // Collar.
  final collar = Path()
    ..moveTo(h.dx - 100, h.dy + 120)
    ..quadraticBezierTo(h.dx, h.dy + 170, h.dx + 100, h.dy + 120);
  c.drawPath(collar, stroke(const Color(0xFFE53950), 22));
  c.drawCircle(h + const Offset(0, 168), 18, ball(h + const Offset(0, 168), 18, const Color(0xFFFFC83A)));
  // Ball.
  const bp = Offset(250, 690);
  c.drawCircle(bp, 44, ball(bp, 44, const Color(0xFFFF4F64)));
  c.drawArc(Rect.fromCircle(center: bp, radius: 44), -0.4, 1.6, false, stroke(const Color(0xFFFFFFFF), 6));
  vignette(c, 0.16);
}

void sceneElephant(Canvas c) {
  sky(c, const [Color(0xFF4B2A7B), Color(0xFFE2557A), Color(0xFFFFA94D), Color(0xFFFFD98A)], const [0, 0.4, 0.75, 1]);
  glowSun(c, const Offset(540, 470), 120, const Color(0xFFFFB347), const Color(0xFFFFD27A));
  birds(c, const Rect.fromLTWH(600, 120, 300, 140), 9, const Color(0xFF3A1E3F), 31);
  hills(c, 520, 18, const [Color(0xFFC77A3A), Color(0xFF9A5428)], 32, freq: 0.6);
  // Acacia trees.
  void acacia(Offset b, double s) {
    final trunk = Path()
      ..moveTo(b.dx - 8 * s, b.dy)
      ..lineTo(b.dx - 2 * s, b.dy - 120 * s)
      ..lineTo(b.dx - 40 * s, b.dy - 170 * s)
      ..lineTo(b.dx - 30 * s, b.dy - 174 * s)
      ..lineTo(b.dx + 4 * s, b.dy - 130 * s)
      ..lineTo(b.dx + 40 * s, b.dy - 176 * s)
      ..lineTo(b.dx + 48 * s, b.dy - 170 * s)
      ..lineTo(b.dx + 10 * s, b.dy - 115 * s)
      ..lineTo(b.dx + 8 * s, b.dy)
      ..close();
    c.drawPath(trunk, fill(const Color(0xFF2E1A2A)));
    ellipse(c, b + Offset(0, -185 * s), 260 * s, 50 * s, fill(const Color(0xFF2E1A2A)));
    ellipse(c, b + Offset(-30 * s, -205 * s), 160 * s, 36 * s, fill(const Color(0xFF2E1A2A)));
  }

  acacia(const Offset(130, 540), 1.2);
  acacia(const Offset(900, 525), 0.9);
  c.drawRect(const Rect.fromLTWH(0, 530, kW, 240), vgrad(530, kH, const [Color(0xFFE0A24E), Color(0xFFB8732E)]));
  grass(
    c,
    const Rect.fromLTWH(0, 540, kW, 240),
    600,
    const [Color(0xFFCB8A3A), Color(0xFFE8B45E), Color(0xFF9E6428)],
    33,
    h: 30,
  );

  const g1 = Color(0xFFA7A3B5);
  const g2 = Color(0xFF6F6A84);
  groundShadow(c, const Offset(500, 720), 560, 60, 0.35);
  for (final x in [300.0, 380.0, 560.0, 640.0]) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, 540, 78, 180), const Radius.circular(20)),
      lin(Offset(x, 0), Offset(x + 78, 0), const [g1, g2]),
    );
    for (var k = 0; k < 3; k++) {
      ellipse(c, Offset(x + 18 + k * 21, 716), 16, 10, fill(const Color(0xFFE9E3D6)));
    }
  }
  ellipse(
    c,
    const Offset(470, 500),
    460,
    300,
    rad(const Offset(420, 430), 320, const [Color(0xFFC8C3D6), g1, g2], const [0, 0.55, 1]),
  );
  // Tail.
  c.drawPath(
    Path()
      ..moveTo(250, 480)
      ..quadraticBezierTo(215, 540, 225, 600),
    stroke(g2, 10),
  );
  // Head.
  const h = Offset(720, 420);
  c.drawCircle(h, 130, rad(h - const Offset(40, 40), 180, const [Color(0xFFCFCADB), g1, g2], const [0, 0.6, 1]));
  // Trunk.
  final trunk = Path()
    ..moveTo(h.dx + 70, h.dy + 50)
    ..cubicTo(h.dx + 110, h.dy + 160, h.dx + 60, h.dy + 230, h.dx + 120, h.dy + 270)
    ..quadraticBezierTo(h.dx + 160, h.dy + 280, h.dx + 165, h.dy + 245);
  c.drawPath(trunk, stroke(g2, 62));
  c.drawPath(trunk, stroke(g1, 50));
  for (var k = 0; k < 6; k++) {
    final y = h.dy + 110 + k * 26;
    c.drawLine(
      Offset(h.dx + 82 + (k > 3 ? 15 : 0), y),
      Offset(h.dx + 118 + (k > 3 ? 20 : 0), y + 4),
      stroke(withA(g2, 0.7), 3),
    );
  }
  // Ear.
  final ear = Path()
    ..moveTo(h.dx - 40, h.dy - 110)
    ..cubicTo(h.dx - 200, h.dy - 150, h.dx - 230, h.dy + 80, h.dx - 120, h.dy + 150)
    ..quadraticBezierTo(h.dx - 60, h.dy + 90, h.dx - 40, h.dy - 110)
    ..close();
  c.drawPath(
    ear,
    rad(h - const Offset(130, 0), 170, const [Color(0xFFC79AA5), Color(0xFF8F86A3), g2], const [0, 0.5, 1]),
  );
  // Tusk.
  final tusk = Path()
    ..moveTo(h.dx + 40, h.dy + 90)
    ..quadraticBezierTo(h.dx + 80, h.dy + 150, h.dx + 150, h.dy + 150)
    ..quadraticBezierTo(h.dx + 90, h.dy + 120, h.dx + 62, h.dy + 78)
    ..close();
  c.drawPath(tusk, fill(const Color(0xFFFFF7E6)));
  eye(c, h + const Offset(40, -20), 15, const Color(0xFF3B2A1F));
  c.drawArc(Rect.fromCircle(center: h + const Offset(40, -24), radius: 22), 3.6, 1.6, false, stroke(g2, 4));
  // Baby elephant.
  const bh = Offset(190, 610);
  for (final x in [120.0, 210.0]) {
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 640, 42, 80), const Radius.circular(14)), fill(g1));
  }
  ellipse(c, const Offset(170, 640), 170, 120, rad(const Offset(150, 610), 120, const [Color(0xFFCBC6D8), g1]));
  c.drawCircle(bh + const Offset(80, -20), 55, fill(g1));
  ellipse(c, bh + const Offset(55, -10), 60, 80, fill(const Color(0xFFB9A2B4)));
  c.drawPath(
    Path()
      ..moveTo(bh.dx + 120, bh.dy - 5)
      ..quadraticBezierTo(bh.dx + 145, bh.dy + 50, bh.dx + 130, bh.dy + 90),
    stroke(g1, 24),
  );
  eye(c, bh + const Offset(98, -30), 7, const Color(0xFF3B2A1F));
  vignette(c, 0.25);
}

void sceneParrot(Canvas c) {
  sky(c, const [Color(0xFF0F5E3A), Color(0xFF2E9A5C), Color(0xFF8FD18B)], const [0, 0.55, 1]);
  c.drawCircle(
    const Offset(780, 180),
    240,
    rad(const Offset(780, 180), 240, const [Color(0x66FFF6B0), Color(0x00FFF6B0)]),
  );
  final r = SeededRandom(41);
  void leaf(Offset p, double len, double angle, Color col) {
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(angle);
    final path = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(len * 0.5, -len * 0.28, len, 0)
      ..quadraticBezierTo(len * 0.5, len * 0.28, 0, 0)
      ..close();
    c.drawPath(path, lin(Offset.zero, Offset(0, len * 0.3), [Color.lerp(col, const Color(0xFFFFFFFF), 0.2)!, col]));
    c.drawLine(Offset.zero, Offset(len * 0.95, 0), stroke(withA(const Color(0xFF0B3D20), 0.5), 2.5));
    c.restore();
  }

  const greens = [Color(0xFF1E7A3E), Color(0xFF2E9447), Color(0xFF45B05A), Color(0xFF16632F), Color(0xFF5CC46A)];
  for (var i = 0; i < 46; i++) {
    final side = i.isEven ? r.range(-40, 260) : r.range(760, 1060);
    leaf(Offset(side, r.range(-40, 800)), r.range(120, 260), r.range(0, math.pi * 2), greens[r.nextInt(5)]);
  }
  for (var i = 0; i < 6; i++) {
    final x = 60.0 + i * 180;
    final v = Path()
      ..moveTo(x, 0)
      ..cubicTo(x + 40, 120, x - 30, 220, x + 20, 320 + i % 3 * 40);
    c.drawPath(v, stroke(const Color(0xFF2B6B32), 5));
  }
  // Hibiscus.
  for (final p in [const Offset(150, 620), const Offset(880, 300), const Offset(930, 660)]) {
    for (var k = 0; k < 5; k++) {
      final a = k / 5 * math.pi * 2;
      c.drawCircle(p + Offset(math.cos(a), math.sin(a)) * 28, 30, fill(const Color(0xFFFF4D6D)));
    }
    c.drawCircle(p, 16, fill(const Color(0xFFFFD166)));
  }
  // Branch.
  final branch = Path()
    ..moveTo(-20, 600)
    ..quadraticBezierTo(400, 520, 1040, 560);
  c.drawPath(branch, stroke(const Color(0xFF4E3220), 46));
  c.drawPath(branch, stroke(const Color(0xFF6E4A30), 34));
  // Tail feathers.
  for (var k = 0; k < 3; k++) {
    final t = Path()
      ..moveTo(520 + k * 18, 520)
      ..lineTo(600 + k * 40, 780)
      ..lineTo(640 + k * 40, 780)
      ..lineTo(560 + k * 18, 520)
      ..close();
    c.drawPath(
      t,
      lin(const Offset(0, 520), const Offset(0, 780), [
        const Color(0xFFE4282E),
        k == 1 ? const Color(0xFF2E7DF0) : const Color(0xFFB8161E),
      ]),
    );
  }
  // Body.
  c.save();
  c.translate(520, 420);
  c.rotate(-0.25);
  ellipse(
    c,
    Offset.zero,
    190,
    300,
    rad(
      const Offset(-30, -60),
      220,
      const [Color(0xFFFF5A4A), Color(0xFFE02020), Color(0xFF9E1018)],
      const [0, 0.6, 1],
    ),
  );
  // Wing.
  final wing = Path()
    ..moveTo(30, -90)
    ..quadraticBezierTo(120, -10, 90, 150)
    ..quadraticBezierTo(40, 120, 10, 40)
    ..close();
  c.drawPath(
    wing,
    lin(
      const Offset(0, -90),
      const Offset(0, 150),
      const [Color(0xFFFFD23F), Color(0xFF3CB44B), Color(0xFF2B73E6), Color(0xFF1C4FB8)],
      const [0, 0.3, 0.6, 1],
    ),
  );
  for (var k = 0; k < 5; k++) {
    c.drawLine(
      Offset(40 + k * 8.0, -30 + k * 30.0),
      Offset(90 + k * 2.0, -10 + k * 34.0),
      stroke(const Color(0x55000000), 2),
    );
  }
  c.restore();
  // Head.
  const h = Offset(455, 245);
  c.drawCircle(
    h,
    88,
    rad(
      h - const Offset(25, 30),
      120,
      const [Color(0xFFFF6B57), Color(0xFFE32222), Color(0xFFA9141B)],
      const [0, 0.6, 1],
    ),
  );
  ellipse(c, h + const Offset(-22, 8), 80, 92, fill(const Color(0xFFFFF4EE)));
  for (var k = 0; k < 4; k++) {
    c.drawLine(h + Offset(-50, -10 + k * 14.0), h + Offset(-10, -14 + k * 14.0), stroke(const Color(0x55C8203A), 2));
  }
  eye(c, h + const Offset(-14, -6), 13, const Color(0xFFFFD23F));
  final beakTop = Path()
    ..moveTo(h.dx - 60, h.dy - 22)
    ..quadraticBezierTo(h.dx - 125, h.dy - 18, h.dx - 112, h.dy + 50)
    ..quadraticBezierTo(h.dx - 100, h.dy + 22, h.dx - 62, h.dy + 22)
    ..close();
  c.drawPath(beakTop, lin(Offset(h.dx - 120, 0), Offset(h.dx - 60, 0), const [Color(0xFF3A3A3A), Color(0xFFEDE6D6)]));
  final beakBottom = Path()
    ..moveTo(h.dx - 62, h.dy + 24)
    ..quadraticBezierTo(h.dx - 95, h.dy + 30, h.dx - 92, h.dy + 54)
    ..quadraticBezierTo(h.dx - 70, h.dy + 56, h.dx - 52, h.dy + 40)
    ..close();
  c.drawPath(beakBottom, fill(const Color(0xFF2A2A2A)));
  // Feet.
  for (final x in [480.0, 545.0]) {
    for (var k = -1; k <= 1; k++) {
      c.drawLine(Offset(x, 540), Offset(x + k * 16, 572), stroke(const Color(0xFF6B6B72), 10));
    }
  }
  vignette(c, 0.3);
}

void sceneTiger(Canvas c) {
  sky(c, const [Color(0xFF2E7D4F), Color(0xFF9CCB6A), Color(0xFFE8D77A)], const [0, 0.6, 1]);
  final r = SeededRandom(51);
  for (var i = 0; i < 40; i++) {
    final p = Offset(r.range(0, kW), r.range(0, kH));
    c.drawCircle(p, r.range(14, 46), fill(withA(const Color(0xFFFFF7C2), r.range(0.06, 0.2))));
  }
  grass(
    c,
    const Rect.fromLTWH(0, 200, kW, 600),
    500,
    const [Color(0xFF4F8F3A), Color(0xFF6FAE44), Color(0xFF3B7A30)],
    52,
    h: 120,
  );

  const o1 = Color(0xFFFF9A3C);
  const o2 = Color(0xFFD9611C);
  const black = Color(0xFF1C1410);
  const white = Color(0xFFFFF8EE);
  const h = Offset(512, 410);
  // Ears.
  for (final s in [-1.0, 1.0]) {
    final e = h + Offset(s * 205, -200);
    c.drawCircle(e, 78, fill(black));
    c.drawCircle(e, 66, fill(o1));
    c.drawCircle(e + Offset(-s * 6, 8), 42, fill(white));
  }
  // Mane / head.
  final head = Path()
    ..moveTo(h.dx, h.dy - 260)
    ..cubicTo(h.dx + 230, h.dy - 260, h.dx + 330, h.dy - 60, h.dx + 300, h.dy + 120)
    ..cubicTo(h.dx + 270, h.dy + 280, h.dx + 110, h.dy + 330, h.dx, h.dy + 330)
    ..cubicTo(h.dx - 110, h.dy + 330, h.dx - 270, h.dy + 280, h.dx - 300, h.dy + 120)
    ..cubicTo(h.dx - 330, h.dy - 60, h.dx - 230, h.dy - 260, h.dx, h.dy - 260)
    ..close();
  c.drawPath(head, rad(h - const Offset(0, 80), 360, const [Color(0xFFFFB25E), o1, o2], const [0, 0.55, 1]));
  // Cheeks.
  for (final s in [-1.0, 1.0]) {
    final cheek = Path()
      ..moveTo(h.dx, h.dy + 30)
      ..quadraticBezierTo(h.dx + s * 240, h.dy + 40, h.dx + s * 300, h.dy + 150)
      ..quadraticBezierTo(h.dx + s * 200, h.dy + 300, h.dx, h.dy + 320)
      ..close();
    c.drawPath(cheek, fill(white));
    ellipse(c, h + Offset(s * 80, -95), 110, 50, fill(white));
  }
  // Stripes.
  void stripe(Offset a, Offset ctrl, Offset b, double w) {
    final p = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
    c.drawPath(p, stroke(black, w));
  }

  for (var k = -2; k <= 2; k++) {
    stripe(
      h + Offset(k * 34.0, -255),
      h + Offset(k * 24.0, -200),
      h + Offset(k * 16.0, -150 + k.abs() * 20.0),
      16 - k.abs() * 3.0,
    );
  }
  for (final s in [-1.0, 1.0]) {
    for (var k = 0; k < 4; k++) {
      final y = h.dy - 120 + k * 70.0;
      stripe(Offset(h.dx + s * 318, y), Offset(h.dx + s * 250, y + 10), Offset(h.dx + s * (200 - k * 10), y + 34), 18);
    }
    stripe(h + Offset(s * 150, 150), h + Offset(s * 190, 170), h + Offset(s * 240, 150), 12);
    stripe(h + Offset(s * 130, 200), h + Offset(s * 170, 225), h + Offset(s * 220, 215), 12);
  }
  // Eyes.
  for (final s in [-1.0, 1.0]) {
    final e = h + Offset(s * 98, -40);
    final almond = Path()
      ..moveTo(e.dx - 58, e.dy + 4)
      ..quadraticBezierTo(e.dx, e.dy - 62, e.dx + 58, e.dy - 4)
      ..quadraticBezierTo(e.dx, e.dy + 56, e.dx - 58, e.dy + 4)
      ..close();
    c.drawPath(almond, fill(black));
    c.save();
    c.clipPath(almond);
    eye(c, e, 42, const Color(0xFFB7D94C), white: false);
    c.restore();
  }
  // Muzzle.
  ellipse(c, h + const Offset(-52, 120), 120, 100, fill(white));
  ellipse(c, h + const Offset(52, 120), 120, 100, fill(white));
  final nose = Path()
    ..moveTo(h.dx - 50, h.dy + 50)
    ..lineTo(h.dx + 50, h.dy + 50)
    ..quadraticBezierTo(h.dx + 20, h.dy + 100, h.dx, h.dy + 104)
    ..quadraticBezierTo(h.dx - 20, h.dy + 100, h.dx - 50, h.dy + 50)
    ..close();
  c.drawPath(nose, vgrad(h.dy + 50, h.dy + 104, const [Color(0xFFF08A8A), Color(0xFFB8505A)]));
  c.drawPath(
    Path()
      ..moveTo(h.dx, h.dy + 104)
      ..lineTo(h.dx, h.dy + 140)
      ..moveTo(h.dx - 50, h.dy + 150)
      ..quadraticBezierTo(h.dx, h.dy + 170, h.dx + 50, h.dy + 150),
    stroke(black, 6),
  );
  for (final s in [-1.0, 1.0]) {
    for (var k = 0; k < 3; k++) {
      c.drawCircle(h + Offset(s * (40 + k * 22.0), 128 + (k % 2) * 14.0), 4, fill(const Color(0xFF6B4A3A)));
      c.drawLine(
        h + Offset(s * 90, 130 + k * 14.0),
        h + Offset(s * 300, 110 + k * 30.0),
        stroke(const Color(0xDDFFFFFF), 2.5),
      );
    }
  }
  grass(c, const Rect.fromLTWH(0, 690, kW, 90), 220, const [Color(0xFF3F7F30), Color(0xFF5D9E3A)], 53, h: 90);
  vignette(c, 0.3);
}

void sceneFox(Canvas c) {
  sky(c, const [Color(0xFFFFC46B), Color(0xFFF58A42), Color(0xFFB4492A)], const [0, 0.6, 1]);
  final r = SeededRandom(61);
  for (var i = 0; i < 9; i++) {
    final x = i * 125.0 + r.range(-30, 30);
    c.drawRect(Rect.fromLTWH(x, 0, r.range(26, 48), 620), fill(const Color(0xFF5A2E1E)));
    for (var k = 0; k < 4; k++) {
      final p = Offset(x + r.range(-60, 90), r.range(-20, 240));
      c.drawCircle(
        p,
        r.range(60, 110),
        ball(
          p,
          100,
          [const Color(0xFFE8642B), const Color(0xFFF2A03A), const Color(0xFFC9482A), const Color(0xFFFFC15A)][r
              .nextInt(4)],
        ),
      );
    }
  }
  c.drawRect(const Rect.fromLTWH(0, 560, kW, 210), vgrad(560, kH, const [Color(0xFFB86A33), Color(0xFF7A3F22)]));
  for (var i = 0; i < 160; i++) {
    final p = Offset(r.range(0, kW), r.range(i < 120 ? 560 : 0, kH));
    c.save();
    c.translate(p.dx, p.dy);
    c.rotate(r.range(0, math.pi * 2));
    ellipse(
      c,
      Offset.zero,
      r.range(14, 26),
      r.range(7, 12),
      fill(const [Color(0xFFE8642B), Color(0xFFFFB23F), Color(0xFFC9382A), Color(0xFF9C5A2A)][r.nextInt(4)]),
    );
    c.restore();
  }
  // Mushrooms.
  for (final p in [const Offset(150, 690), const Offset(195, 705), const Offset(880, 680)]) {
    c.drawRect(Rect.fromCenter(center: p + const Offset(0, -12), width: 16, height: 30), fill(const Color(0xFFFFF1DC)));
    c.drawArc(
      Rect.fromCenter(center: p + const Offset(0, -26), width: 56, height: 44),
      math.pi,
      math.pi,
      true,
      fill(const Color(0xFFE53935)),
    );
    c.drawCircle(p + const Offset(-8, -36), 5, fill(const Color(0xFFFFFFFF)));
    c.drawCircle(p + const Offset(10, -32), 4, fill(const Color(0xFFFFFFFF)));
  }
  const o1 = Color(0xFFF57C2A);
  const o2 = Color(0xFFC2501A);
  const white = Color(0xFFFFF7EC);
  const black = Color(0xFF2A1A14);
  groundShadow(c, const Offset(530, 740), 460, 56, 0.35);
  // Tail.
  final tail = Path()
    ..moveTo(600, 700)
    ..cubicTo(780, 720, 860, 600, 800, 470)
    ..cubicTo(760, 560, 700, 620, 590, 640)
    ..close();
  c.drawPath(tail, lin(const Offset(600, 700), const Offset(800, 470), const [o2, o1, Color(0xFFFFA45A)]));
  final tip = Path()
    ..moveTo(800, 470)
    ..cubicTo(830, 520, 820, 560, 790, 590)
    ..quadraticBezierTo(780, 530, 800, 470)
    ..close();
  c.drawPath(tip, fill(white));
  // Body.
  ellipse(
    c,
    const Offset(520, 600),
    280,
    300,
    rad(const Offset(480, 540), 220, const [Color(0xFFFF9B4E), o1, o2], const [0, 0.6, 1]),
  );
  ellipse(c, const Offset(500, 600), 130, 220, fill(white));
  for (final x in [440.0, 560.0]) {
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 640, 50, 110), const Radius.circular(24)), fill(black));
  }
  // Head.
  const h = Offset(500, 370);
  for (final s in [-1.0, 1.0]) {
    final ear = Path()
      ..moveTo(h.dx + s * 40, h.dy - 70)
      ..lineTo(h.dx + s * 125, h.dy - 210)
      ..lineTo(h.dx + s * 150, h.dy - 40)
      ..close();
    c.drawPath(ear, fill(o1));
    final tipE = Path()
      ..moveTo(h.dx + s * 108, h.dy - 182)
      ..lineTo(h.dx + s * 125, h.dy - 210)
      ..lineTo(h.dx + s * 133, h.dy - 165)
      ..close();
    c.drawPath(tipE, fill(black));
    final inner = Path()
      ..moveTo(h.dx + s * 70, h.dy - 70)
      ..lineTo(h.dx + s * 120, h.dy - 165)
      ..lineTo(h.dx + s * 130, h.dy - 60)
      ..close();
    c.drawPath(inner, fill(const Color(0xFF6B2E1A)));
  }
  final face = Path()
    ..moveTo(h.dx - 170, h.dy - 10)
    ..quadraticBezierTo(h.dx - 150, h.dy - 120, h.dx, h.dy - 120)
    ..quadraticBezierTo(h.dx + 150, h.dy - 120, h.dx + 170, h.dy - 10)
    ..quadraticBezierTo(h.dx + 90, h.dy + 60, h.dx, h.dy + 120)
    ..quadraticBezierTo(h.dx - 90, h.dy + 60, h.dx - 170, h.dy - 10)
    ..close();
  c.drawPath(face, rad(h - const Offset(20, 40), 190, const [Color(0xFFFFA45A), o1, o2], const [0, 0.6, 1]));
  for (final s in [-1.0, 1.0]) {
    final cheek = Path()
      ..moveTo(h.dx + s * 170, h.dy - 10)
      ..quadraticBezierTo(h.dx + s * 60, h.dy + 10, h.dx + s * 10, h.dy + 30)
      ..quadraticBezierTo(h.dx + s * 30, h.dy + 90, h.dx, h.dy + 120)
      ..quadraticBezierTo(h.dx + s * 90, h.dy + 60, h.dx + s * 170, h.dy - 10)
      ..close();
    c.drawPath(cheek, fill(white));
    final e = h + Offset(s * 62, -30);
    final almond = Path()
      ..moveTo(e.dx - 30, e.dy + 4)
      ..quadraticBezierTo(e.dx, e.dy - 26, e.dx + 30, e.dy - 4)
      ..quadraticBezierTo(e.dx, e.dy + 22, e.dx - 30, e.dy + 4)
      ..close();
    c.drawPath(almond, fill(black));
    c.save();
    c.clipPath(almond);
    eye(c, e, 20, const Color(0xFFD99A26), white: false);
    c.restore();
  }
  ellipse(c, h + const Offset(0, 112), 40, 28, fill(black));
  c.drawCircle(h + const Offset(-8, 106), 5, fill(const Color(0x88FFFFFF)));
  vignette(c, 0.3);
}

void sceneOwl(Canvas c) {
  sky(c, const [Color(0xFF070B2E), Color(0xFF1A2A6C), Color(0xFF3A4A9A)], const [0, 0.6, 1]);
  stars(c, 140, 71, maxY: kH);
  const m = Offset(800, 170);
  c.drawCircle(m, 260, rad(m, 260, const [Color(0x55FFF4C4), Color(0x00FFF4C4)]));
  c.drawCircle(m, 100, rad(m - const Offset(30, 30), 130, const [Color(0xFFFFFDF0), Color(0xFFF2E4B0)]));
  for (final o in [const Offset(-30, -20), const Offset(25, 30), const Offset(40, -35)]) {
    c.drawCircle(m + o, 14, fill(const Color(0x33B8A06A)));
  }
  for (var i = 0; i < 6; i++) {
    pine(c, Offset(i * 190.0 + 40, 700), 380 + (i % 3) * 60.0, const Color(0xFF0E1E40));
  }
  // Branch.
  final branch = Path()
    ..moveTo(-20, 640)
    ..quadraticBezierTo(500, 580, 1040, 640);
  c.drawPath(branch, stroke(const Color(0xFF3A2416), 52));
  c.drawPath(branch, stroke(const Color(0xFF5A3A24), 38));
  for (final p in [const Offset(160, 610), const Offset(850, 615)]) {
    for (var k = 0; k < 3; k++) {
      c.save();
      c.translate(p.dx + k * 30, p.dy - 10);
      c.rotate(-0.8 + k * 0.5);
      ellipse(c, const Offset(0, -30), 34, 70, fill(const Color(0xFF2F7A4A)));
      c.restore();
    }
  }
  const b1 = Color(0xFF9C6B45);
  const b2 = Color(0xFF6B4228);
  const o = Offset(512, 430);
  // Wings.
  ellipse(c, o + const Offset(-150, 40), 120, 270, fill(b2));
  ellipse(c, o + const Offset(150, 40), 120, 270, fill(b2));
  // Body.
  ellipse(
    c,
    o + const Offset(0, 30),
    320,
    380,
    rad(o - const Offset(40, 60), 260, const [Color(0xFFC08A5C), b1, b2], const [0, 0.6, 1]),
  );
  ellipse(c, o + const Offset(0, 90), 200, 240, fill(const Color(0xFFF1D9B5)));
  for (var row = 0; row < 5; row++) {
    for (var k = -2; k <= 2; k++) {
      final p = o + Offset(k * 32.0 + (row.isEven ? 0 : 16), 20 + row * 40.0);
      if ((p - (o + const Offset(0, 90))).distance > 110) continue;
      c.drawPath(
        Path()
          ..moveTo(p.dx - 10, p.dy)
          ..lineTo(p.dx, p.dy + 9)
          ..lineTo(p.dx + 10, p.dy),
        stroke(const Color(0xFF9C6B45), 4),
      );
    }
  }
  // Ear tufts.
  for (final s in [-1.0, 1.0]) {
    final t = Path()
      ..moveTo(o.dx + s * 70, o.dy - 140)
      ..lineTo(o.dx + s * 140, o.dy - 230)
      ..lineTo(o.dx + s * 150, o.dy - 110)
      ..close();
    c.drawPath(t, fill(b2));
  }
  // Facial discs and eyes.
  for (final s in [-1.0, 1.0]) {
    final e = o + Offset(s * 68, -80);
    c.drawCircle(e, 80, fill(const Color(0xFFE8C99A)));
    c.drawCircle(e, 56, fill(const Color(0xFF2A1A10)));
    eye(c, e, 50, const Color(0xFFFFB31F), white: false);
  }
  final beak = Path()
    ..moveTo(o.dx - 18, o.dy - 40)
    ..lineTo(o.dx + 18, o.dy - 40)
    ..lineTo(o.dx, o.dy)
    ..close();
  c.drawPath(beak, fill(const Color(0xFFF2A33A)));
  for (final s in [-1.0, 1.0]) {
    for (var k = -1; k <= 1; k++) {
      ellipse(c, o + Offset(s * 60 + k * 16, 198), 16, 30, fill(const Color(0xFFF2A33A)));
    }
  }
  // Fireflies.
  final r = SeededRandom(72);
  for (var i = 0; i < 18; i++) {
    final p = Offset(r.range(0, kW), r.range(300, 760));
    c.drawCircle(p, 12, fill(const Color(0x44FFF27A)));
    c.drawCircle(p, 4, fill(const Color(0xFFFFF59A)));
  }
  vignette(c, 0.3);
}

void _penguin(Canvas c, Offset base, double s, {bool flap = false}) {
  const black = Color(0xFF1E2433);
  groundShadow(c, base, 200 * s, 30 * s, 0.25);
  ellipse(
    c,
    base + Offset(0, -160 * s),
    190 * s,
    300 * s,
    rad(base + Offset(-30 * s, -220 * s), 220 * s, const [Color(0xFF3A4560), black]),
  );
  ellipse(
    c,
    base + Offset(0, -135 * s),
    130 * s,
    230 * s,
    vgrad(base.dy - 250 * s, base.dy, const [Color(0xFFFFFFFF), Color(0xFFDCE8F5)]),
  );
  c.drawCircle(base + Offset(0, -300 * s), 70 * s, fill(black));
  ellipse(c, base + Offset(-28 * s, -250 * s), 50 * s, 40 * s, fill(const Color(0xFFFFC13A)));
  ellipse(c, base + Offset(28 * s, -250 * s), 50 * s, 40 * s, fill(const Color(0xFFFFC13A)));
  ellipse(c, base + Offset(0, -232 * s), 70 * s, 34 * s, fill(const Color(0xFFFFE9B0)));
  for (final sx in [-1.0, 1.0]) {
    c.save();
    c.translate(base.dx + sx * 92 * s, base.dy - 170 * s);
    c.rotate(-sx * (flap ? 0.8 : 0.12));
    ellipse(c, Offset(0, 50 * s), 40 * s, 150 * s, fill(black));
    c.restore();
    eye(c, base + Offset(sx * 26 * s, -312 * s), 13 * s, const Color(0xFF2B2B2B));
    ellipse(c, base + Offset(sx * 38 * s, -6 * s), 60 * s, 22 * s, fill(const Color(0xFFFF9A2E)));
  }
  final beak = Path()
    ..moveTo(base.dx - 16 * s, base.dy - 292 * s)
    ..lineTo(base.dx + 16 * s, base.dy - 292 * s)
    ..lineTo(base.dx, base.dy - 262 * s)
    ..close();
  c.drawPath(beak, fill(const Color(0xFFFF8A1E)));
}

void scenePenguin(Canvas c) {
  sky(c, const [Color(0xFF6FA8E8), Color(0xFFBFD9F5), Color(0xFFFCE3E8)], const [0, 0.6, 1]);
  glowSun(c, const Offset(200, 150), 50, const Color(0xFFFFF1C1), const Color(0xFFFFFFFF));
  mountains(c, 420, 200, const [Color(0xFFE6F0FA), Color(0xFFAFC8E6)], 81, peaks: 4, snow: const Color(0xFFFFFFFF));
  c.drawRect(const Rect.fromLTWH(0, 420, kW, 140), vgrad(420, 560, const [Color(0xFF3D86C6), Color(0xFF2A62A0)]));
  waterLines(c, const Rect.fromLTWH(0, 430, kW, 120), 60, const Color(0x55FFFFFF), 82);
  for (final b in [const Rect.fromLTWH(640, 360, 220, 90), const Rect.fromLTWH(80, 390, 140, 60)]) {
    final p = Path()
      ..moveTo(b.left, b.bottom)
      ..lineTo(b.left + b.width * 0.2, b.top + 20)
      ..lineTo(b.left + b.width * 0.5, b.top)
      ..lineTo(b.left + b.width * 0.8, b.top + 30)
      ..lineTo(b.right, b.bottom)
      ..close();
    c.drawPath(p, lin(b.topLeft, b.bottomRight, const [Color(0xFFFFFFFF), Color(0xFFA9CBEB)]));
  }
  final ice = Path()
    ..moveTo(0, 540)
    ..quadraticBezierTo(300, 500, 600, 530)
    ..quadraticBezierTo(850, 550, kW, 520)
    ..lineTo(kW, kH)
    ..lineTo(0, kH)
    ..close();
  c.drawPath(ice, vgrad(500, kH, const [Color(0xFFFFFFFF), Color(0xFFD3E5F7)]));
  final r = SeededRandom(83);
  for (var i = 0; i < 30; i++) {
    ellipse(
      c,
      Offset(r.range(0, kW), r.range(560, kH)),
      r.range(40, 140),
      r.range(6, 14),
      fill(const Color(0x2290B4DC)),
    );
  }
  _penguin(c, const Offset(420, 720), 1.3);
  _penguin(c, const Offset(690, 715), 0.75, flap: true);
  for (var i = 0; i < 120; i++) {
    c.drawCircle(Offset(r.range(0, kW), r.range(0, kH)), r.range(1.5, 5), fill(const Color(0xCCFFFFFF)));
  }
  vignette(c, 0.15);
}
