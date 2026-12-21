import 'dart:math' as math;
import 'dart:ui';

import '../core/utils/seeded_random.dart';
import 'art_kit.dart';

void _wheel(Canvas c, Offset p, double r, {Color rim = const Color(0xFFD8DDE6)}) {
  c.drawCircle(p, r, fill(const Color(0xFF1E1E24)));
  c.drawCircle(
    p,
    r * 0.62,
    rad(p - Offset(r * 0.2, r * 0.2), r, [const Color(0xFFFFFFFF), rim, const Color(0xFF7A8090)]),
  );
  for (var k = 0; k < 5; k++) {
    final a = k / 5 * math.pi * 2;
    c.drawLine(p, p + Offset(math.cos(a), math.sin(a)) * r * 0.55, stroke(const Color(0xFF8A90A0), r * 0.08));
  }
  c.drawCircle(p, r * 0.16, fill(const Color(0xFF4A4F5C)));
}

void _road(Canvas c, double top, {Color color = const Color(0xFF4A4E5E)}) {
  c.drawRect(
    Rect.fromLTWH(0, top, kW, kH - top),
    vgrad(top, kH, [color, Color.lerp(color, const Color(0xFF000000), 0.3)!]),
  );
  for (var x = 20.0; x < kW; x += 140) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, top + (kH - top) * 0.55, 80, 12), const Radius.circular(6)),
      fill(const Color(0xFFFFE07A)),
    );
  }
  c.drawRect(Rect.fromLTWH(0, top, kW, 10), fill(const Color(0xFFBFC4D0)));
}

void _skyline(Canvas c, double base, Color color, int seed, {bool lit = false}) {
  final r = SeededRandom(seed);
  var x = -20.0;
  while (x < kW) {
    final w = r.range(50, 110);
    final h = r.range(80, 260);
    final rect = Rect.fromLTWH(x, base - h, w, h);
    c.drawRect(rect, fill(color));
    if (lit) {
      windows(
        c,
        rect.deflate(6),
        (w / 22).floor(),
        (h / 26).floor(),
        const Color(0xFFFFE08A),
        withA(color, 0),
        r.nextUint32(),
      );
    } else {
      windows(
        c,
        rect.deflate(6),
        (w / 22).floor(),
        (h / 26).floor(),
        const Color(0x33FFFFFF),
        const Color(0x11000000),
        r.nextUint32(),
      );
    }
    x += w + r.range(2, 12);
  }
}

void sceneCar(Canvas c) {
  sky(c, const [Color(0xFF7CC8FF), Color(0xFFD9F1FF)]);
  glowSun(c, const Offset(860, 110), 50, const Color(0xFFFFE680), const Color(0xFFFFF7C0));
  cloud(c, const Offset(220, 100), 220);
  cloud(c, const Offset(560, 150), 160);
  _skyline(c, 470, const Color(0xFF9DB5D9), 3);
  _skyline(c, 480, const Color(0xFF7D97C4), 4);
  for (var i = 0; i < 7; i++) {
    tree(c, Offset(60 + i * 150.0, 520), 150, leaf: i.isEven ? const Color(0xFF3FAE4A) : const Color(0xFF5CC25A));
  }
  c.drawRect(const Rect.fromLTWH(0, 500, kW, 30), fill(const Color(0xFF6CC35A)));
  _road(c, 525);
  // Car.
  const red = Color(0xFFE53935);
  final body = Path()
    ..moveTo(200, 640)
    ..lineTo(195, 575)
    ..quadraticBezierTo(200, 545, 250, 538)
    ..lineTo(370, 530)
    ..quadraticBezierTo(420, 440, 500, 435)
    ..lineTo(650, 435)
    ..quadraticBezierTo(720, 440, 770, 525)
    ..lineTo(840, 540)
    ..quadraticBezierTo(870, 548, 870, 590)
    ..lineTo(868, 640)
    ..close();
  groundShadow(c, const Offset(530, 670), 760, 50, 0.4);
  c.drawPath(body, vgrad(430, 640, const [Color(0xFFFF6B5E), red, Color(0xFFA51F1F)]));
  final win = Path()
    ..moveTo(400, 528)
    ..quadraticBezierTo(440, 460, 505, 455)
    ..lineTo(560, 455)
    ..lineTo(560, 528)
    ..close()
    ..moveTo(585, 455)
    ..lineTo(645, 455)
    ..quadraticBezierTo(700, 462, 735, 528)
    ..lineTo(585, 528)
    ..close();
  c.drawPath(win, lin(const Offset(420, 455), const Offset(720, 528), const [Color(0xFFBEE7FF), Color(0xFF5AA7E0)]));
  c.drawLine(const Offset(300, 560), const Offset(840, 560), stroke(const Color(0x55FFFFFF), 5));
  c.drawLine(const Offset(572, 530), const Offset(572, 630), stroke(const Color(0x55000000), 3));
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(600, 570, 40, 10), const Radius.circular(5)),
    fill(const Color(0xFFDDDDDD)),
  );
  ellipse(c, const Offset(850, 570), 30, 22, fill(const Color(0xFFFFF4B0)));
  c.drawRect(const Rect.fromLTWH(196, 575, 18, 24), fill(const Color(0xFFFF8A65)));
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(185, 615, 700, 26), const Radius.circular(13)),
    fill(const Color(0xFF3A3F4B)),
  );
  _wheel(c, const Offset(330, 640), 62);
  _wheel(c, const Offset(740, 640), 62);
  vignette(c, 0.18);
}

void sceneTrain(Canvas c) {
  sky(c, const [Color(0xFF8ED0FF), Color(0xFFE7F6FF)]);
  cloud(c, const Offset(800, 110), 220);
  mountains(c, 420, 280, const [Color(0xFF8BA3D6), Color(0xFF6C85BE)], 7, peaks: 4, snow: const Color(0xFFF4F8FF));
  hills(c, 460, 50, const [Color(0xFF7CCB63), Color(0xFF4EA449)], 8);
  for (var i = 0; i < 10; i++) {
    pine(c, Offset(i * 110.0 + 20, 520), 120, const Color(0xFF2F7D3E));
  }
  // River.
  c.drawRect(const Rect.fromLTWH(0, 600, kW, 170), vgrad(600, kH, const [Color(0xFF4FA3E0), Color(0xFF2B6CB0)]));
  waterLines(c, const Rect.fromLTWH(0, 610, kW, 150), 50, const Color(0x66FFFFFF), 9);
  // Bridge.
  c.drawRect(const Rect.fromLTWH(0, 470, kW, 30), vgrad(470, 500, const [Color(0xFFB26A3C), Color(0xFF7A4526)]));
  for (var i = 0; i < 5; i++) {
    final x = i * 230.0 - 30;
    final arch = Path()
      ..moveTo(x, 500)
      ..lineTo(x + 230, 500)
      ..lineTo(x + 230, 660)
      ..lineTo(x + 200, 660)
      ..quadraticBezierTo(x + 115, 520, x + 30, 660)
      ..lineTo(x, 660)
      ..close();
    c.drawPath(arch, vgrad(500, 660, const [Color(0xFFC07A48), Color(0xFF8A5030)]));
    for (var y = 515.0; y < 660; y += 26) {
      c.drawLine(Offset(x, y), Offset(x + 230, y), stroke(const Color(0x33000000), 2));
    }
  }
  // Train.
  const colors = [Color(0xFF2E8BFF), Color(0xFFFFC83A), Color(0xFF2EC46E), Color(0xFFF2475B)];
  for (var k = 0; k < 4; k++) {
    final x = 120.0 + k * 200;
    final rect = Rect.fromLTWH(x, 380, 185, 92);
    c.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(14)),
      vgrad(380, 472, [Color.lerp(colors[k], const Color(0xFFFFFFFF), 0.25)!, colors[k]]),
    );
    c.drawRect(Rect.fromLTWH(x, 450, 185, 10), fill(const Color(0x33000000)));
    for (var w = 0; w < 3; w++) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x + 16 + w * 56, 398, 40, 34), const Radius.circular(6)),
        fill(const Color(0xFFDDF3FF)),
      );
    }
    _wheel(c, Offset(x + 40, 474), 18);
    _wheel(c, Offset(x + 145, 474), 18);
    if (k < 3) c.drawRect(Rect.fromLTWH(x + 185, 440, 15, 8), fill(const Color(0xFF333333)));
  }
  // Engine (front, right).
  const e = Rect.fromLTWH(920, 360, 150, 112);
  c.drawRRect(
    RRect.fromRectAndCorners(e, topLeft: const Radius.circular(14), topRight: const Radius.circular(60)),
    vgrad(360, 472, const [Color(0xFFFF6B5E), Color(0xFFC62828)]),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(935, 375, 60, 44), const Radius.circular(8)),
    fill(const Color(0xFFDDF3FF)),
  );
  _wheel(c, const Offset(960, 474), 18);
  // Smoke.
  for (var k = 0; k < 6; k++) {
    c.drawCircle(
      Offset(900 - k * 70.0, 300 - k * 20.0),
      30.0 + k * 8,
      fill(withA(const Color(0xFFFFFFFF), 0.7 - k * 0.1)),
    );
  }
  vignette(c, 0.18);
}

void scenePlane(Canvas c) {
  sky(c, const [Color(0xFF3A2A7A), Color(0xFF8E4FB0), Color(0xFFFF8E72), Color(0xFFFFD08A)], const [0, 0.35, 0.75, 1]);
  glowSun(c, const Offset(250, 600), 90, const Color(0xFFFFC46B), const Color(0xFFFFD9A0));
  stars(c, 50, 10, maxY: 200);
  for (final p in [
    const Offset(150, 470),
    const Offset(520, 560),
    const Offset(860, 500),
    const Offset(350, 690),
    const Offset(760, 700),
  ]) {
    cloud(c, p, 320, color: const Color(0xFFFFD4C2), alpha: 0.9);
  }
  // Contrail.
  c.drawLine(const Offset(-20, 420), const Offset(470, 300), stroke(const Color(0x88FFFFFF), 14));
  c.drawLine(const Offset(-20, 446), const Offset(470, 326), stroke(const Color(0x66FFFFFF), 10));
  c.save();
  c.translate(620, 270);
  c.rotate(-0.24);
  // Far wing.
  final farWing = Path()
    ..moveTo(-10, -10)
    ..lineTo(80, -160)
    ..lineTo(130, -160)
    ..lineTo(90, -10)
    ..close();
  c.drawPath(farWing, fill(const Color(0xFFB8C4D8)));
  // Fuselage.
  final body = Path()
    ..moveTo(-220, -20)
    ..lineTo(180, -30)
    ..quadraticBezierTo(270, -25, 290, 10)
    ..quadraticBezierTo(270, 40, 180, 40)
    ..lineTo(-220, 30)
    ..quadraticBezierTo(-250, 5, -220, -20)
    ..close();
  c.drawPath(body, vgrad(-30, 40, const [Color(0xFFFFFFFF), Color(0xFFD6DEEA), Color(0xFF9AA8C0)]));
  c.drawLine(const Offset(-200, 18), const Offset(250, 22), stroke(const Color(0xFF2E8BFF), 8));
  for (var k = 0; k < 12; k++) {
    c.drawCircle(Offset(-150 + k * 28.0, -4), 6, fill(const Color(0xFF2B3A5A)));
  }
  final cockpit = Path()
    ..moveTo(230, -18)
    ..quadraticBezierTo(262, -14, 274, 0)
    ..lineTo(235, 0)
    ..close();
  c.drawPath(cockpit, fill(const Color(0xFF2B3A5A)));
  // Tail.
  final tail = Path()
    ..moveTo(-200, -20)
    ..lineTo(-260, -130)
    ..lineTo(-215, -130)
    ..lineTo(-130, -22)
    ..close();
  c.drawPath(tail, vgrad(-130, -20, const [Color(0xFFF2475B), Color(0xFFC62838)]));
  // Near wing.
  final wing = Path()
    ..moveTo(-20, 20)
    ..lineTo(100, 200)
    ..lineTo(150, 200)
    ..lineTo(100, 20)
    ..close();
  c.drawPath(wing, vgrad(20, 200, const [Color(0xFFE6ECF5), Color(0xFFA9B6CC)]));
  ellipse(c, const Offset(70, 90), 70, 30, vgrad(75, 105, const [Color(0xFFE0E6F0), Color(0xFF8A96AC)]));
  c.restore();
  birds(c, const Rect.fromLTWH(700, 420, 250, 100), 6, const Color(0xFF4A2A5A), 12);
  vignette(c, 0.2);
}

void sceneBicycle(Canvas c) {
  sky(c, const [Color(0xFFA8E6FF), Color(0xFFE8FAFF)]);
  cloud(c, const Offset(240, 110), 230);
  hills(c, 420, 60, const [Color(0xFFA6DC7C), Color(0xFF77C25E)], 21);
  for (var i = 0; i < 6; i++) {
    tree(
      c,
      Offset(80 + i * 180.0, 470),
      200 + (i % 2) * 40.0,
      leaf: [const Color(0xFFFF9EC4), const Color(0xFF4CAF50), const Color(0xFFFFB3D1)][i % 3],
    );
  }
  c.drawRect(const Rect.fromLTWH(0, 470, kW, 300), vgrad(470, kH, const [Color(0xFF7DCB5F), Color(0xFF4E9E44)]));
  // Path.
  c.drawRect(const Rect.fromLTWH(0, 600, kW, 110), vgrad(600, 710, const [Color(0xFFE9D3A8), Color(0xFFD2B07A)]));
  grass(c, const Rect.fromLTWH(0, 480, kW, 120), 300, const [Color(0xFF4E9E44), Color(0xFF7DCB5F)], 22);
  flowers(
    c,
    const Rect.fromLTWH(0, 700, kW, 70),
    26,
    const [Color(0xFFFF6F91), Color(0xFFFFE15A), Color(0xFFFFFFFF)],
    23,
    size: 9,
  );
  // Lamp posts.
  for (final x in [140.0, 900.0]) {
    c.drawRect(Rect.fromLTWH(x - 6, 360, 12, 250), fill(const Color(0xFF2E3445)));
    c.drawCircle(Offset(x, 350), 26, fill(const Color(0xFFFFF1B0)));
    c.drawCircle(Offset(x, 350), 50, fill(const Color(0x33FFF1B0)));
  }
  // Bicycle.
  const back = Offset(370, 600);
  const front = Offset(680, 600);
  const r = 105.0;
  groundShadow(c, const Offset(525, 708), 560, 30, 0.3);
  for (final w in [back, front]) {
    c.drawCircle(w, r, stroke(const Color(0xFF1E1E24), 16));
    c.drawCircle(w, r - 10, stroke(const Color(0xFFB0B6C2), 3));
    for (var k = 0; k < 16; k++) {
      final a = k / 16 * math.pi * 2;
      c.drawLine(w, w + Offset(math.cos(a), math.sin(a)) * (r - 10), stroke(const Color(0xFFCCD2DC), 2));
    }
    c.drawCircle(w, 10, fill(const Color(0xFF555B66)));
  }
  const crank = Offset(510, 610);
  const seat = Offset(470, 450);
  const head = Offset(640, 445);
  final frame = stroke(const Color(0xFF16A6A0), 16);
  c.drawLine(back, crank, frame);
  c.drawLine(back, seat, frame);
  c.drawLine(seat, crank, frame);
  c.drawLine(seat + const Offset(15, 15), head + const Offset(0, 20), frame);
  c.drawLine(crank, head + const Offset(0, 25), frame);
  c.drawLine(head, front, stroke(const Color(0xFF16A6A0), 14));
  c.drawLine(seat, seat - const Offset(10, 40), stroke(const Color(0xFF555B66), 10));
  ellipse(c, seat - const Offset(10, 48), 90, 26, fill(const Color(0xFF3A2A20)));
  c.drawLine(head, head - const Offset(10, 50), stroke(const Color(0xFF555B66), 10));
  c.drawLine(head - const Offset(50, 60), head - const Offset(-30, 50), stroke(const Color(0xFF2A2A30), 12));
  c.drawCircle(crank, 24, fill(const Color(0xFF555B66)));
  c.drawLine(crank, crank + const Offset(30, 40), stroke(const Color(0xFF2A2A30), 8));
  // Basket with flowers.
  const bk = Rect.fromLTWH(660, 390, 110, 70);
  for (var k = 0; k < 5; k++) {
    flower(
      c,
      Offset(bk.left + 15 + k * 22.0, bk.top - 8),
      20,
      [const Color(0xFFFF6F91), const Color(0xFFFFE15A), const Color(0xFFB98CFF)][k % 3],
    );
  }
  c.drawRRect(
    RRect.fromRectAndRadius(bk, const Radius.circular(10)),
    vgrad(bk.top, bk.bottom, const [Color(0xFFD9A35A), Color(0xFF9A6428)]),
  );
  for (var x = bk.left + 12; x < bk.right; x += 18) {
    c.drawLine(Offset(x, bk.top), Offset(x, bk.bottom), stroke(const Color(0x55603010), 3));
  }
  vignette(c, 0.16);
}

void sceneShip(Canvas c) {
  sky(c, const [Color(0xFF5FB4F0), Color(0xFFCDEBFF)]);
  glowSun(c, const Offset(150, 120), 55, const Color(0xFFFFEC8A), const Color(0xFFFFF7C8));
  cloud(c, const Offset(500, 120), 260);
  cloud(c, const Offset(860, 80), 180);
  // Cliff and lighthouse.
  final cliff = Path()
    ..moveTo(760, 480)
    ..lineTo(800, 360)
    ..lineTo(900, 330)
    ..lineTo(kW, 340)
    ..lineTo(kW, 480)
    ..close();
  c.drawPath(cliff, vgrad(330, 480, const [Color(0xFF8A7560), Color(0xFF5E4A3A)]));
  c.drawPath(
    Path()
      ..moveTo(800, 362)
      ..lineTo(900, 330)
      ..lineTo(kW, 340)
      ..lineTo(kW, 352)
      ..lineTo(805, 372)
      ..close(),
    fill(const Color(0xFF6CC35A)),
  );
  final lh = Path()
    ..moveTo(890, 335)
    ..lineTo(900, 160)
    ..lineTo(940, 160)
    ..lineTo(950, 335)
    ..close();
  c.drawPath(lh, fill(const Color(0xFFFFFFFF)));
  c.save();
  c.clipPath(lh);
  for (var y = 180.0; y < 340; y += 50) {
    c.drawRect(Rect.fromLTWH(880, y, 80, 25), fill(const Color(0xFFE53935)));
  }
  c.restore();
  c.drawRect(const Rect.fromLTWH(895, 125, 50, 36), fill(const Color(0xFFFFE57A)));
  c.drawPath(
    Path()
      ..moveTo(890, 125)
      ..lineTo(920, 95)
      ..lineTo(950, 125)
      ..close(),
    fill(const Color(0xFFC62828)),
  );
  // Sea.
  c.drawRect(const Rect.fromLTWH(0, 440, kW, 330), vgrad(440, kH, const [Color(0xFF2F8FD8), Color(0xFF1B5FA6)]));
  waterLines(c, const Rect.fromLTWH(0, 450, kW, 320), 110, const Color(0x55FFFFFF), 31);
  // Ship.
  final hull = Path()
    ..moveTo(150, 470)
    ..lineTo(760, 470)
    ..lineTo(700, 570)
    ..lineTo(210, 570)
    ..close();
  c.drawPath(hull, vgrad(470, 570, const [Color(0xFF1E3A6E), Color(0xFF0F2142)]));
  c.drawRect(const Rect.fromLTWH(160, 470, 590, 22), fill(const Color(0xFFE53935)));
  for (var k = 0; k < 3; k++) {
    final deck = Rect.fromLTWH(260.0 + k * 40, 400.0 - k * 60, 380.0 - k * 80, 70);
    c.drawRect(deck, vgrad(deck.top, deck.bottom, const [Color(0xFFFFFFFF), Color(0xFFD6E0EE)]));
    for (var w = 0; w < (deck.width / 40).floor(); w++) {
      c.drawCircle(Offset(deck.left + 22 + w * 40.0, deck.center.dy), 9, fill(const Color(0xFF2B5C9A)));
    }
  }
  c.drawRect(const Rect.fromLTWH(470, 210, 60, 70), vgrad(210, 280, const [Color(0xFFFFC83A), Color(0xFFE09A12)]));
  c.drawRect(const Rect.fromLTWH(470, 210, 60, 14), fill(const Color(0xFF1E1E24)));
  for (var k = 0; k < 4; k++) {
    c.drawCircle(
      Offset(540.0 + k * 40, 190.0 - k * 22),
      22.0 + k * 6,
      fill(withA(const Color(0xFFFFFFFF), 0.75 - k * 0.15)),
    );
  }
  ellipse(c, const Offset(455, 575), 640, 26, fill(const Color(0x55FFFFFF)));
  birds(c, const Rect.fromLTWH(300, 120, 400, 120), 7, const Color(0xFF34495E), 32);
  vignette(c, 0.18);
}

void sceneRickshaw(Canvas c) {
  sky(c, const [Color(0xFFFFD98A), Color(0xFFFFF1CF)]);
  // Colourful buildings.
  const cols = [
    Color(0xFFFF8A65),
    Color(0xFF4FC3F7),
    Color(0xFFFFD54F),
    Color(0xFFBA68C8),
    Color(0xFF81C784),
    Color(0xFFF06292),
  ];
  final r = SeededRandom(41);
  var x = -10.0;
  var i = 0;
  while (x < kW) {
    final w = r.range(140, 200);
    final h = r.range(260, 380);
    final rect = Rect.fromLTWH(x, 520 - h, w, h);
    c.drawRect(
      rect,
      vgrad(rect.top, rect.bottom, [Color.lerp(cols[i % 6], const Color(0xFFFFFFFF), 0.15)!, cols[i % 6]]),
    );
    c.drawRect(
      Rect.fromLTWH(x - 6, rect.top - 14, w + 12, 18),
      fill(Color.lerp(cols[i % 6], const Color(0xFF000000), 0.25)!),
    );
    for (var row = 0; row < (h / 90).floor(); row++) {
      for (var k = 0; k < 2; k++) {
        final wr = Rect.fromLTWH(x + 25 + k * (w / 2), rect.top + 30 + row * 90.0, w / 2 - 50, 55);
        c.drawRRect(
          RRect.fromRectAndCorners(wr, topLeft: Radius.circular(wr.width / 2), topRight: Radius.circular(wr.width / 2)),
          fill(const Color(0xFF3A5A8A)),
        );
        c.drawRect(Rect.fromLTWH(wr.left - 6, wr.bottom, wr.width + 12, 8), fill(const Color(0xFFFFFFFF)));
      }
    }
    x += w;
    i++;
  }
  // Bunting.
  for (var k = 0; k < 20; k++) {
    final px = k * 55.0;
    c.drawPath(
      Path()
        ..moveTo(px, 60)
        ..lineTo(px + 40, 66)
        ..lineTo(px + 20, 100)
        ..close(),
      fill(cols[k % 6]),
    );
  }
  c.drawLine(const Offset(0, 60), const Offset(kW, 66), stroke(const Color(0xFF6B4226), 3));
  _road(c, 520, color: const Color(0xFF5A5560));
  // Auto-rickshaw.
  const green = Color(0xFF1E9E4A);
  const yellow = Color(0xFFFFCC1F);
  groundShadow(c, const Offset(520, 690), 600, 50, 0.4);
  final canopy = Path()
    ..moveTo(300, 600)
    ..lineTo(300, 380)
    ..quadraticBezierTo(310, 300, 420, 290)
    ..lineTo(700, 290)
    ..quadraticBezierTo(760, 300, 770, 380)
    ..lineTo(770, 470)
    ..lineTo(300, 470)
    ..close();
  c.drawPath(canopy, vgrad(290, 470, [const Color(0xFFFFE066), yellow, const Color(0xFFD9A400)]));
  final body = Path()
    ..moveTo(260, 650)
    ..lineTo(270, 470)
    ..lineTo(800, 470)
    ..quadraticBezierTo(860, 480, 860, 560)
    ..lineTo(850, 650)
    ..close();
  c.drawPath(body, vgrad(470, 650, [const Color(0xFF3CCB6C), green, const Color(0xFF0F6E31)]));
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(330, 330, 200, 130), const Radius.circular(14)),
    fill(const Color(0xFF2A2A30)),
  );
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(560, 320, 180, 140), const Radius.circular(14)),
    lin(const Offset(560, 320), const Offset(740, 460), const [Color(0xFFCFEFFF), Color(0xFF6CB4E6)]),
  );
  c.drawLine(const Offset(280, 520), const Offset(840, 520), stroke(yellow, 10));
  for (var k = 0; k < 6; k++) {
    flower(c, Offset(330 + k * 90.0, 580), 14, cols[k]);
  }
  ellipse(c, const Offset(850, 560), 30, 40, fill(const Color(0xFFFFF4B0)));
  _wheel(c, const Offset(360, 650), 55);
  _wheel(c, const Offset(760, 650), 55);
  vignette(c, 0.18);
}

void sceneTruck(Canvas c) {
  sky(c, const [Color(0xFF6EC6FF), Color(0xFFDFF4FF)]);
  cloud(c, const Offset(250, 100), 220);
  cloud(c, const Offset(800, 140), 180);
  hills(c, 430, 40, const [Color(0xFFCDE58A), Color(0xFF9CCB5A)], 51);
  // Mustard fields.
  c.drawRect(const Rect.fromLTWH(0, 440, kW, 100), vgrad(440, 540, const [Color(0xFFFFE14A), Color(0xFFE8B81F)]));
  flowers(c, const Rect.fromLTWH(0, 445, kW, 90), 120, const [Color(0xFFFFF176), Color(0xFFFFD54F)], 52, size: 6);
  _road(c, 540, color: const Color(0xFF55565E));
  // Truck cargo box.
  const box = Rect.fromLTWH(120, 280, 520, 310);
  groundShadow(c, const Offset(500, 690), 780, 50, 0.4);
  c.drawRRect(
    RRect.fromRectAndRadius(box, const Radius.circular(12)),
    vgrad(box.top, box.bottom, const [Color(0xFFFF7043), Color(0xFFD84315)]),
  );
  // Decorative bands.
  const deco = [Color(0xFF1E88E5), Color(0xFFFFEB3B), Color(0xFF43A047), Color(0xFFE91E63), Color(0xFF8E24AA)];
  for (var k = 0; k < 5; k++) {
    c.drawRect(Rect.fromLTWH(box.left, box.top + 10 + k * 14.0, box.width, 10), fill(deco[k]));
  }
  for (var k = 0; k < 13; k++) {
    final p = Offset(box.left + 20 + k * 40.0, box.bottom - 30);
    c.drawPath(
      Path()
        ..moveTo(p.dx - 16, p.dy + 20)
        ..lineTo(p.dx, p.dy - 10)
        ..lineTo(p.dx + 16, p.dy + 20)
        ..close(),
      fill(deco[k % 5]),
    );
  }
  // Central medallion: lotus and peacock-like fan.
  const m = Offset(380, 450);
  c.drawCircle(m, 95, fill(const Color(0xFFFFF3E0)));
  for (var k = 0; k < 12; k++) {
    final a = k / 12 * math.pi * 2;
    c.save();
    c.translate(m.dx, m.dy);
    c.rotate(a);
    ellipse(c, const Offset(0, -55), 30, 60, fill(deco[k % 5]));
    c.restore();
  }
  c.drawCircle(m, 30, fill(const Color(0xFFFFC107)));
  c.drawCircle(m, 14, fill(const Color(0xFFE91E63)));
  for (final p in [const Offset(190, 420), const Offset(570, 420)]) {
    for (var k = 0; k < 6; k++) {
      final a = k / 6 * math.pi * 2;
      c.drawCircle(p + Offset(math.cos(a), math.sin(a)) * 22, 14, fill(const Color(0xFFFFEB3B)));
    }
    c.drawCircle(p, 14, fill(const Color(0xFF1E88E5)));
  }
  // Cab.
  final cab = Path()
    ..moveTo(650, 600)
    ..lineTo(650, 330)
    ..quadraticBezierTo(650, 300, 690, 300)
    ..lineTo(820, 300)
    ..quadraticBezierTo(900, 310, 900, 420)
    ..lineTo(900, 600)
    ..close();
  c.drawPath(cab, vgrad(300, 600, const [Color(0xFF29B6F6), Color(0xFF0277BD)]));
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(690, 330, 170, 110), const Radius.circular(12)),
    lin(const Offset(690, 330), const Offset(860, 440), const [Color(0xFFE1F5FE), Color(0xFF81D4FA)]),
  );
  c.drawRect(const Rect.fromLTWH(650, 270, 240, 30), fill(const Color(0xFFFFEB3B)));
  for (var k = 0; k < 8; k++) {
    c.drawCircle(Offset(665 + k * 30.0, 285), 8, fill(deco[k % 5]));
  }
  c.drawRRect(
    RRect.fromRectAndRadius(const Rect.fromLTWH(110, 585, 800, 30), const Radius.circular(10)),
    fill(const Color(0xFF2E2E36)),
  );
  _wheel(c, const Offset(240, 615), 58);
  _wheel(c, const Offset(420, 615), 58);
  _wheel(c, const Offset(780, 615), 58);
  vignette(c, 0.18);
}

void _balloon(Canvas c, Offset p, double r, List<Color> stripes) {
  final env = Path()
    ..moveTo(p.dx, p.dy + r * 1.25)
    ..cubicTo(p.dx - r * 1.4, p.dy + r * 0.3, p.dx - r * 1.1, p.dy - r * 1.1, p.dx, p.dy - r * 1.05)
    ..cubicTo(p.dx + r * 1.1, p.dy - r * 1.1, p.dx + r * 1.4, p.dy + r * 0.3, p.dx, p.dy + r * 1.25)
    ..close();
  c.save();
  c.clipPath(env);
  final n = stripes.length * 2;
  for (var k = 0; k < n; k++) {
    final x0 = p.dx - r * 1.2 + k * (r * 2.4 / n);
    c.drawRect(Rect.fromLTWH(x0, p.dy - r * 1.2, r * 2.4 / n + 1, r * 2.6), fill(stripes[k % stripes.length]));
  }
  c.drawRect(
    Rect.fromLTWH(p.dx - r * 1.3, p.dy - r * 1.3, r * 2.6, r * 2.8),
    rad(
      p - Offset(r * 0.4, r * 0.5),
      r * 1.6,
      const [Color(0x55FFFFFF), Color(0x00FFFFFF), Color(0x55000000)],
      const [0, 0.5, 1],
    ),
  );
  c.restore();
  c.drawLine(p + Offset(-r * 0.3, r * 1.15), p + Offset(-r * 0.18, r * 1.55), stroke(const Color(0xFF5A4030), 2));
  c.drawLine(p + Offset(r * 0.3, r * 1.15), p + Offset(r * 0.18, r * 1.55), stroke(const Color(0xFF5A4030), 2));
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: p + Offset(0, r * 1.65), width: r * 0.42, height: r * 0.26),
      Radius.circular(r * 0.05),
    ),
    fill(const Color(0xFF8D5A2B)),
  );
}

void sceneBalloons(Canvas c) {
  sky(c, const [Color(0xFF6BB8F0), Color(0xFFFFD6A5)]);
  glowSun(c, const Offset(800, 560), 80, const Color(0xFFFFE08A), const Color(0xFFFFE9B8));
  cloud(c, const Offset(200, 200), 200, alpha: 0.85);
  cloud(c, const Offset(700, 120), 240, alpha: 0.85);
  hills(c, 600, 50, const [Color(0xFF9ACD7A), Color(0xFF6BAA55)], 61);
  hills(c, 680, 40, const [Color(0xFF6FB24F), Color(0xFF3F8A3A)], 62);
  for (var i = 0; i < 8; i++) {
    tree(c, Offset(40 + i * 135.0, 720), 90, leaf: const Color(0xFF3E8E3E));
  }
  _balloon(c, const Offset(300, 300), 130, const [Color(0xFFF2475B), Color(0xFFFFC83A)]);
  _balloon(c, const Offset(640, 260), 100, const [Color(0xFF2E8BFF), Color(0xFFFFFFFF)]);
  _balloon(c, const Offset(850, 380), 70, const [Color(0xFF2EC46E), Color(0xFFFF9A2E)]);
  _balloon(c, const Offset(110, 520), 55, const [Color(0xFFA35CFF), Color(0xFFFF5C8A)]);
  _balloon(c, const Offset(520, 520), 45, const [Color(0xFF33DDF0), Color(0xFFFFE066)]);
  birds(c, const Rect.fromLTWH(380, 80, 220, 80), 5, const Color(0xFF4A4A6A), 63);
  vignette(c, 0.16);
}
