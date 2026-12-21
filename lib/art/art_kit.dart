import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui';

import '../core/utils/seeded_random.dart';

/// Drawing toolkit for the bundled artwork. Every scene is painted on a
/// 1024 x 768 canvas and scaled to the requested size.
const double kW = 1024;
const double kH = 768;

Paint fill(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

Paint stroke(Color c, double w, {StrokeCap cap = StrokeCap.round}) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = cap
  ..strokeJoin = StrokeJoin.round;

List<double>? _stops(List<Color> colors, List<double>? stops) =>
    stops ?? (colors.length == 2 ? null : List.generate(colors.length, (i) => i / (colors.length - 1)));

Paint lin(Offset a, Offset b, List<Color> colors, [List<double>? stops]) =>
    Paint()..shader = ui.Gradient.linear(a, b, colors, _stops(colors, stops));

Paint rad(Offset c, double r, List<Color> colors, [List<double>? stops]) =>
    Paint()..shader = ui.Gradient.radial(c, r, colors, _stops(colors, stops));

Paint vgrad(double top, double bottom, List<Color> colors, [List<double>? stops]) =>
    lin(Offset(0, top), Offset(0, bottom), colors, stops);

Color withA(Color c, double a) => c.withValues(alpha: a);

void sky(Canvas c, List<Color> colors, [List<double>? stops]) =>
    c.drawRect(const Rect.fromLTWH(0, 0, kW, kH), vgrad(0, kH, colors, stops));

void glowSun(Canvas c, Offset p, double r, Color core, Color glow) {
  c.drawCircle(p, r * 3.2, rad(p, r * 3.2, [withA(glow, 0.5), withA(glow, 0.0)]));
  c.drawCircle(p, r, rad(p - Offset(r * 0.3, r * 0.3), r * 1.4, [const Color(0xFFFFFFF0), core]));
}

void cloud(Canvas c, Offset p, double w, {Color color = const Color(0xFFFFFFFF), double alpha = 0.95}) {
  final h = w * 0.32;
  final paint = Paint()
    ..shader = ui.Gradient.linear(Offset(p.dx, p.dy - h), Offset(p.dx, p.dy + h * 0.5), [
      withA(color, alpha),
      withA(Color.lerp(color, const Color(0xFF9FB4D8), 0.35)!, alpha),
    ]);
  final path = Path()
    ..addOval(Rect.fromCenter(center: p + Offset(-w * 0.25, 0), width: w * 0.45, height: h * 1.1))
    ..addOval(Rect.fromCenter(center: p + Offset(0, -h * 0.35), width: w * 0.5, height: h * 1.6))
    ..addOval(Rect.fromCenter(center: p + Offset(w * 0.25, -h * 0.05), width: w * 0.45, height: h * 1.2))
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: p + Offset(0, h * 0.2), width: w, height: h * 0.7),
        Radius.circular(h * 0.35),
      ),
    );
  c.drawPath(path, paint);
}

/// Rolling hills from [baseY] down to the bottom.
void hills(Canvas c, double baseY, double amp, List<Color> colors, int seed, {double freq = 1, double bottom = kH}) {
  final r = SeededRandom(seed);
  final p1 = r.range(0, 6), p2 = r.range(0, 6), p3 = r.range(0, 6);
  final path = Path()..moveTo(0, bottom);
  for (var x = 0.0; x <= kW; x += 8) {
    final t = x / kW;
    final y =
        baseY -
        amp *
            (0.55 * math.sin(t * math.pi * 2 * freq + p1) +
                0.3 * math.sin(t * math.pi * 4.3 * freq + p2) +
                0.15 * math.sin(t * math.pi * 9 * freq + p3));
    path.lineTo(x, y);
  }
  path
    ..lineTo(kW, bottom)
    ..close();
  c.drawPath(path, vgrad(baseY - amp, bottom, colors));
}

/// Jagged mountain range.
void mountains(
  Canvas c,
  double baseY,
  double height,
  List<Color> colors,
  int seed, {
  int peaks = 5,
  Color? snow,
  double bottom = kH,
}) {
  final r = SeededRandom(seed);
  final pts = <Offset>[const Offset(-40, 0)];
  final step = (kW + 80) / peaks;
  for (var i = 0; i <= peaks; i++) {
    final x = -40 + i * step + r.range(-step * 0.2, step * 0.2);
    pts.add(Offset(x - step * 0.5, baseY - height * r.range(0.25, 0.45)));
    pts.add(Offset(x, baseY - height * r.range(0.7, 1.0)));
  }
  final path = Path()..moveTo(-40, bottom);
  for (final p in pts.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  path
    ..lineTo(kW + 40, baseY)
    ..lineTo(kW + 40, bottom)
    ..close();
  c.drawPath(path, vgrad(baseY - height, bottom, colors));
  if (snow != null) {
    for (var i = 2; i < pts.length; i += 2) {
      final peak = pts[i];
      final h = (baseY - peak.dy) * 0.28;
      final s = Path()
        ..moveTo(peak.dx, peak.dy)
        ..lineTo(peak.dx - h * 0.75, peak.dy + h)
        ..lineTo(peak.dx - h * 0.3, peak.dy + h * 0.8)
        ..lineTo(peak.dx, peak.dy + h * 1.05)
        ..lineTo(peak.dx + h * 0.35, peak.dy + h * 0.75)
        ..lineTo(peak.dx + h * 0.75, peak.dy + h)
        ..close();
      c.drawPath(s, fill(snow));
    }
  }
  // Shading on the right flanks.
  final shade = Path()..moveTo(-40, bottom);
  for (var i = 2; i < pts.length; i += 2) {
    final peak = pts[i];
    final next = i + 1 < pts.length ? pts[i + 1] : Offset(kW + 40, baseY);
    shade
      ..moveTo(peak.dx, peak.dy)
      ..lineTo(next.dx, next.dy)
      ..lineTo(next.dx, bottom)
      ..lineTo(peak.dx + (next.dx - peak.dx) * 0.2, bottom)
      ..close();
  }
  c.drawPath(shade, fill(const Color(0x22000000)));
}

void stars(Canvas c, int n, int seed, {double maxY = kH * 0.6, double maxR = 2.4}) {
  final r = SeededRandom(seed);
  for (var i = 0; i < n; i++) {
    final p = Offset(r.range(0, kW), r.range(0, maxY));
    final rr = r.range(0.6, maxR);
    c.drawCircle(p, rr * 2.5, fill(const Color(0x22FFFFFF)));
    c.drawCircle(p, rr, fill(Color.fromARGB((r.range(150, 255)).round(), 255, 255, 235)));
  }
}

void sparkleStar(Canvas c, Offset p, double r, Color color) {
  final path = Path()
    ..moveTo(p.dx, p.dy - r)
    ..quadraticBezierTo(p.dx, p.dy, p.dx + r, p.dy)
    ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy + r)
    ..quadraticBezierTo(p.dx, p.dy, p.dx - r, p.dy)
    ..quadraticBezierTo(p.dx, p.dy, p.dx, p.dy - r);
  c.drawPath(path, fill(color));
}

/// Grass blades across an area: adds texture so puzzle pieces differ.
void grass(Canvas c, Rect area, int n, List<Color> colors, int seed, {double h = 26}) {
  final r = SeededRandom(seed);
  for (var i = 0; i < n; i++) {
    final x = r.range(area.left, area.right);
    final y = r.range(area.top, area.bottom);
    final hh = h * r.range(0.5, 1.2) * (0.6 + 0.4 * (y - area.top) / math.max(1, area.height));
    final lean = r.range(-8, 8);
    final p = Path()
      ..moveTo(x - 2.5, y)
      ..quadraticBezierTo(x + lean * 0.4, y - hh * 0.6, x + lean, y - hh)
      ..quadraticBezierTo(x + lean * 0.3 + 1, y - hh * 0.5, x + 2.5, y)
      ..close();
    c.drawPath(p, fill(colors[r.nextInt(colors.length)]));
  }
}

void flower(Canvas c, Offset p, double r, Color petal, {Color center = const Color(0xFFFFD43B), int petals = 5}) {
  for (var i = 0; i < petals; i++) {
    final a = i / petals * math.pi * 2;
    final q = p + Offset(math.cos(a), math.sin(a)) * r * 0.62;
    c.drawCircle(q, r * 0.48, fill(petal));
  }
  c.drawCircle(p, r * 0.36, fill(center));
  c.drawCircle(p - Offset(r * 0.1, r * 0.1), r * 0.12, fill(const Color(0x88FFFFFF)));
}

void flowers(Canvas c, Rect area, int n, List<Color> colors, int seed, {double size = 12}) {
  final r = SeededRandom(seed);
  for (var i = 0; i < n; i++) {
    final p = Offset(r.range(area.left, area.right), r.range(area.top, area.bottom));
    final s = size * r.range(0.6, 1.2) * (0.6 + 0.6 * (p.dy - area.top) / math.max(1, area.height));
    c.drawLine(p, p + Offset(0, s * 1.6), stroke(const Color(0xFF3E8E3E), s * 0.18));
    flower(c, p, s, colors[r.nextInt(colors.length)]);
  }
}

/// Round-crowned tree.
void tree(
  Canvas c,
  Offset base,
  double h, {
  Color leaf = const Color(0xFF3FA34D),
  Color trunk = const Color(0xFF7A4A2A),
}) {
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: base - Offset(0, h * 0.22), width: h * 0.12, height: h * 0.45),
      Radius.circular(h * 0.04),
    ),
    fill(trunk),
  );
  final dark = Color.lerp(leaf, const Color(0xFF0B2A12), 0.35)!;
  final light = Color.lerp(leaf, const Color(0xFFEFFFB0), 0.35)!;
  for (final o in [Offset(-h * 0.2, -h * 0.55), Offset(h * 0.2, -h * 0.55), Offset(0, -h * 0.78)]) {
    final cc = base + o;
    c.drawCircle(cc, h * 0.26, rad(cc - Offset(h * 0.08, h * 0.1), h * 0.32, [light, leaf, dark], [0, 0.55, 1]));
  }
}

/// Pine tree (triangles).
void pine(Canvas c, Offset base, double h, Color color) {
  c.drawRect(
    Rect.fromCenter(center: base - Offset(0, h * 0.06), width: h * 0.08, height: h * 0.14),
    fill(const Color(0xFF5A3A22)),
  );
  final dark = Color.lerp(color, const Color(0xFF000000), 0.25)!;
  for (var i = 0; i < 3; i++) {
    final top = base.dy - h * (0.45 + i * 0.25);
    final w = h * (0.5 - i * 0.1);
    final y0 = base.dy - h * (0.1 + i * 0.22);
    final p = Path()
      ..moveTo(base.dx, top - h * 0.12)
      ..lineTo(base.dx - w / 2, y0)
      ..lineTo(base.dx + w / 2, y0)
      ..close();
    c.drawPath(p, lin(Offset(base.dx - w / 2, 0), Offset(base.dx + w / 2, 0), [color, dark]));
  }
}

void ellipse(Canvas c, Offset center, double w, double h, Paint p) =>
    c.drawOval(Rect.fromCenter(center: center, width: w, height: h), p);

/// Shaded ball (for fruit etc).
Paint ball(Offset center, double r, Color base) => rad(
  center - Offset(r * 0.35, r * 0.4),
  r * 1.5,
  [Color.lerp(base, const Color(0xFFFFFFFF), 0.45)!, base, Color.lerp(base, const Color(0xFF000000), 0.45)!],
  [0, 0.45, 1],
);

void highlight(Canvas c, Offset center, double r) {
  ellipse(c, center - Offset(r * 0.35, r * 0.45), r * 0.45, r * 0.25, fill(const Color(0x88FFFFFF)));
}

/// Soft shadow ellipse on the ground.
void groundShadow(Canvas c, Offset center, double w, double h, [double a = 0.25]) {
  c.drawOval(
    Rect.fromCenter(center: center, width: w, height: h),
    rad(center, w / 2, [Color.fromRGBO(0, 0, 0, a), const Color(0x00000000)]),
  );
}

/// Wavy water lines for texture.
void waterLines(Canvas c, Rect area, int n, Color color, int seed) {
  final r = SeededRandom(seed);
  for (var i = 0; i < n; i++) {
    final y = r.range(area.top, area.bottom);
    final x = r.range(area.left, area.right);
    final w = r.range(20, 70) * (0.5 + (y - area.top) / math.max(1, area.height));
    c.drawLine(Offset(x, y), Offset(x + w, y), stroke(color, r.range(1.5, 3.5)));
  }
}

/// Checker / pattern backgrounds for still-life scenes.
void tableCloth(Canvas c, Rect area, Color a, Color b, double size) {
  c.drawRect(area, fill(a));
  final p = fill(b);
  for (var y = area.top, row = 0; y < area.bottom; y += size, row++) {
    for (var x = area.left + (row.isEven ? 0 : size); x < area.right; x += size * 2) {
      c.drawRect(Rect.fromLTWH(x, y, size, size), p);
    }
  }
}

void woodPlanks(Canvas c, Rect area, Color base, int seed) {
  c.drawRect(area, vgrad(area.top, area.bottom, [Color.lerp(base, const Color(0xFFFFFFFF), 0.12)!, base]));
  final r = SeededRandom(seed);
  final line = stroke(Color.lerp(base, const Color(0xFF000000), 0.3)!, 2);
  for (var y = area.top + 40; y < area.bottom; y += 46) {
    c.drawLine(Offset(area.left, y), Offset(area.right, y), line);
  }
  final grain = stroke(Color.lerp(base, const Color(0xFF000000), 0.15)!, 1.5);
  for (var i = 0; i < 40; i++) {
    final y = r.range(area.top, area.bottom);
    final x = r.range(area.left, area.right);
    c.drawLine(Offset(x, y), Offset(x + r.range(30, 120), y + r.range(-2, 2)), grain);
  }
}

/// Bird silhouettes ("v" shapes).
void birds(Canvas c, Rect area, int n, Color color, int seed) {
  final r = SeededRandom(seed);
  for (var i = 0; i < n; i++) {
    final p = Offset(r.range(area.left, area.right), r.range(area.top, area.bottom));
    final s = r.range(8, 16);
    final path = Path()
      ..moveTo(p.dx - s, p.dy)
      ..quadraticBezierTo(p.dx - s * 0.5, p.dy - s * 0.5, p.dx, p.dy)
      ..quadraticBezierTo(p.dx + s * 0.5, p.dy - s * 0.5, p.dx + s, p.dy);
    c.drawPath(path, stroke(color, 2.5));
  }
}

/// Vignette to give scenes depth.
void vignette(Canvas c, [double a = 0.28]) {
  c.drawRect(
    const Rect.fromLTWH(0, 0, kW, kH),
    rad(const Offset(kW / 2, kH / 2), kW * 0.72, [const Color(0x00000000), Color.fromRGBO(0, 0, 10, a)], [0.6, 1]),
  );
}

/// Eye with iris, pupil and catch-light.
void eye(Canvas c, Offset p, double r, Color iris, {bool white = true}) {
  if (white) c.drawCircle(p, r, fill(const Color(0xFFFFFFFF)));
  c.drawCircle(p, r * 0.72, rad(p, r * 0.72, [Color.lerp(iris, const Color(0xFFFFFFFF), 0.3)!, iris]));
  c.drawCircle(p, r * 0.4, fill(const Color(0xFF14121C)));
  c.drawCircle(p - Offset(r * 0.25, r * 0.28), r * 0.2, fill(const Color(0xFFFFFFFF)));
  c.drawCircle(p + Offset(r * 0.2, r * 0.22), r * 0.08, fill(const Color(0xCCFFFFFF)));
}

/// Window grid for buildings (lit randomly).
void windows(Canvas c, Rect r, int cols, int rows, Color lit, Color dark, int seed, {double litChance = 0.55}) {
  final rnd = SeededRandom(seed);
  final w = r.width / cols;
  final h = r.height / rows;
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      final rect = Rect.fromLTWH(r.left + x * w + w * 0.22, r.top + y * h + h * 0.2, w * 0.56, h * 0.55);
      c.drawRect(rect, fill(rnd.nextDouble() < litChance ? lit : dark));
    }
  }
}
