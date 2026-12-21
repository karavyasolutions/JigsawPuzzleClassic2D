import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// Deep navy/purple backdrop with slowly drifting puzzle pieces, glowing
/// orbs and twinkling sparkles. One cheap CustomPainter, no rebuilds.
class GameBackground extends StatefulWidget {
  const GameBackground({super.key, required this.child, this.animate = true, this.bright = false});

  final Widget child;
  final bool animate;

  /// Cheerful sky-blue variant used behind the puzzle board.
  final bool bright;

  @override
  State<GameBackground> createState() => _GameBackgroundState();
}

class _GameBackgroundState extends State<GameBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(seconds: 40));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(painter: _BackgroundPainter(_c, bright: widget.bright)),
        ),
        widget.child,
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.anim, {this.bright = false}) : super(repaint: anim);

  final Animation<double> anim;
  final bool bright;

  static final List<_Floater> _floaters = List.generate(14, (i) {
    final r = math.Random(i * 31 + 7);
    return _Floater(
      x: r.nextDouble(),
      y: r.nextDouble(),
      size: 18 + r.nextDouble() * 34,
      speed: 0.4 + r.nextDouble() * 0.8,
      phase: r.nextDouble() * math.pi * 2,
      color: AppColors.pieceColors[i % AppColors.pieceColors.length],
      spin: (r.nextDouble() - 0.5) * 2,
    );
  });

  void _paintBright(Canvas canvas, Size size, double t) {
    // Sunny glow and soft bubbles.
    final sun = Offset(size.width * 0.85, size.height * 0.04);
    canvas.drawCircle(
      sun,
      size.width * 0.75,
      Paint()..shader = ui.Gradient.radial(sun, size.width * 0.75, [const Color(0x66FFF6C8), const Color(0x00FFF6C8)]),
    );
    final r = math.Random(11);
    for (var i = 0; i < 16; i++) {
      final c = Offset(r.nextDouble() * size.width, r.nextDouble() * size.height);
      final rad = 10 + r.nextDouble() * 34;
      canvas.drawCircle(c, rad, Paint()..color = Colors.white.withValues(alpha: 0.07));
      canvas.drawCircle(
        c,
        rad,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = Colors.white.withValues(alpha: 0.14),
      );
    }
    // Fluffy clouds along the bottom.
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.13);
    for (var i = 0; i < 7; i++) {
      final x = size.width * (i / 6);
      canvas.drawCircle(Offset(x, size.height * 1.02), size.width * (0.16 + 0.05 * (i % 3)), cloud);
    }
    // A few happy puzzle pieces floating around.
    for (final f in _floaters.take(8)) {
      final p = Offset(size.width * f.x, size.height * f.y);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(f.phase);
      final path = miniPiecePath(f.size * 0.8);
      canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: 0.10));
      canvas.restore();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          bright
              ? const [Color(0xFF63CBFF), Color(0xFF2F86F0), Color(0xFF2350C8)]
              : const [Color(0xFF1C1356), Color(0xFF130E3D), Color(0xFF0B0826)],
          const [0, 0.55, 1],
        ),
    );
    // Soft glowing orbs.
    void orb(Offset c, double r, Color col) {
      canvas.drawCircle(
        c,
        r,
        Paint()..shader = ui.Gradient.radial(c, r, [col.withValues(alpha: 0.35), col.withValues(alpha: 0)]),
      );
    }

    final t = anim.value * math.pi * 2;
    if (bright) {
      _paintBright(canvas, size, t);
      return;
    }
    orb(
      Offset(size.width * (0.15 + 0.05 * math.sin(t)), size.height * 0.12),
      size.width * 0.7,
      const Color(0xFF6A3BD6),
    );
    orb(
      Offset(size.width * (0.95 + 0.04 * math.cos(t)), size.height * 0.55),
      size.width * 0.6,
      const Color(0xFF1E6BD6),
    );
    orb(
      Offset(size.width * 0.3, size.height * (1.0 + 0.03 * math.sin(t * 2))),
      size.width * 0.7,
      const Color(0xFFB0329A),
    );

    for (final f in _floaters) {
      final dy = (f.y - anim.value * f.speed) % 1.0;
      final p = Offset(size.width * f.x + math.sin(t * f.speed + f.phase) * 18, size.height * (dy * 1.2 - 0.1));
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(t * f.spin * 0.3 + f.phase);
      final path = miniPiecePath(f.size);
      canvas.drawPath(path, Paint()..color = f.color.withValues(alpha: 0.10));
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = f.color.withValues(alpha: 0.22),
      );
      canvas.restore();
    }
    // Sparkles.
    final sp = Paint()..color = AppColors.yellow;
    for (var i = 0; i < 18; i++) {
      final r = math.Random(i * 97 + 3);
      final p = Offset(r.nextDouble() * size.width, r.nextDouble() * size.height);
      final tw = 0.5 + 0.5 * math.sin(t * 6 + i * 1.7);
      sp.color = AppColors.yellow.withValues(alpha: 0.25 + 0.55 * tw);
      canvas.drawCircle(p, 1.2 + 1.6 * tw, sp);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) => false;
}

class _Floater {
  _Floater({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
    required this.color,
    required this.spin,
  });

  final double x, y, size, speed, phase, spin;
  final Color color;
}

/// A classic puzzle piece outline centred on the origin (decoration only).
/// [tabs]: top, right, bottom, left; 1 = tab out, -1 = blank in, 0 = flat.
Path miniPiecePath(double s, {List<int> tabs = const [1, 1, -1, -1]}) {
  final h = s / 2;
  final path = Path()..moveTo(-h, -h);
  void edge(Offset a, Offset b, int sign) {
    final d = b - a;
    final len = d.distance;
    final dir = d / len;
    final normal = Offset(dir.dy, -dir.dx);
    Offset p(double x, double y) => a + dir * (x * len) + normal * (y * len * sign);
    if (sign == 0) {
      path.lineTo(b.dx, b.dy);
      return;
    }
    final pts = [
      p(0.2, 0),
      p(0.5, -0.1),
      p(0.4, 0.1),
      p(0.3, 0.3),
      p(0.7, 0.3),
      p(0.6, 0.1),
      p(0.5, -0.1),
      p(0.8, 0),
      b,
    ];
    for (var i = 0; i < pts.length; i += 3) {
      path.cubicTo(pts[i].dx, pts[i].dy, pts[i + 1].dx, pts[i + 1].dy, pts[i + 2].dx, pts[i + 2].dy);
    }
  }

  edge(Offset(-h, -h), Offset(h, -h), tabs[0]);
  edge(Offset(h, -h), Offset(h, h), tabs[1]);
  edge(Offset(h, h), Offset(-h, h), tabs[2]);
  edge(Offset(-h, h), Offset(-h, -h), tabs[3]);
  path.close();
  return path;
}
