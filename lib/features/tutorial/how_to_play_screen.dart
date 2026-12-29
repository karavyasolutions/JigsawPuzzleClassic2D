import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../game_engine/services/puzzle_image_loader.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Screen 16: interactive tutorial. A tiny 2 x 2 swap puzzle: the player
/// drags one tile onto the other, they swap, join and the picture is done.
/// Shown on first launch; a "seen" flag is saved.
class HowToPlayScreen extends StatefulWidget {
  const HowToPlayScreen({super.key, this.firstLaunch = false});

  final bool firstLaunch;

  @override
  State<HowToPlayScreen> createState() => _HowToPlayScreenState();
}

class _HowToPlayScreenState extends State<HowToPlayScreen> with TickerProviderStateMixin {
  late final AnimationController _ghost = AnimationController(vsync: this, duration: const Duration(milliseconds: 2000))
    ..repeat();
  late final AnimationController _swap = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  ui.Image? _image;

  /// board[cell] = tile. Top two tiles start swapped.
  List<int> _board = [1, 0, 2, 3];
  int? _drag;
  Offset _dragDelta = Offset.zero;
  bool get _solved => _board[0] == 0 && _board[1] == 1 && _board[2] == 2 && _board[3] == 3;
  int get _step => _solved ? 3 : (_drag != null ? 1 : 0);

  @override
  void initState() {
    super.initState();
    final pics = app.catalog.allBundledPictures;
    if (pics.isNotEmpty) {
      PuzzleImageLoader.thumb(pics.first).then((img) {
        if (mounted) setState(() => _image = img);
      });
    }
  }

  @override
  void dispose() {
    _ghost.dispose();
    _swap.dispose();
    super.dispose();
  }

  void _done() {
    app.settings.markTutorialSeen();
    if (widget.firstLaunch) {
      AppRoutes.home(context);
    } else {
      Navigator.of(context).pop();
    }
  }

  void _reset() => setState(() {
    _board = [1, 0, 2, 3];
    _swap.value = 0;
  });

  @override
  Widget build(BuildContext context) {
    const steps = [
      '1. Drag a tile onto another tile',
      '2. The two tiles swap places',
      '3. Right neighbours join together',
      '4. Finish the picture to win!',
    ];
    return Scaffold(
      body: GameBackground(
        bright: true,
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final demoH = math.min(300.0, box.maxHeight * 0.42);
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            children: [
                              const OutlinedTitle('HOW TO PLAY', size: 40),
                              const SizedBox(height: 14),
                              SizedBox(
                                height: demoH,
                                child: Center(
                                  child: AspectRatio(aspectRatio: 4 / 3, child: _demo()),
                                ),
                              ),
                              const SizedBox(height: 18),
                              for (var i = 0; i < steps.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _StepRow(
                                    text: steps[i],
                                    active: i == _step || (i == 2 && _solved),
                                    done: _solved || i < _step,
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Text(
                                'Tap a tile, then tap another, to swap without dragging.\nUse two fingers to zoom on big puzzles.',
                                textAlign: TextAlign.center,
                                style: AppText.body(14, weight: FontWeight.w600),
                              ),
                              const SizedBox(height: 18),
                              Button3D(
                                label: 'GOT IT',
                                icon: Icons.check_rounded,
                                color: AppColors.green,
                                height: 62,
                                width: double.infinity,
                                onTap: _done,
                              ),
                              if (_solved) ...[
                                const SizedBox(height: 10),
                                Button3D(
                                  label: 'TRY AGAIN',
                                  icon: Icons.refresh_rounded,
                                  color: AppColors.orange,
                                  height: 50,
                                  width: 220,
                                  onTap: _reset,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const BannerAdSlot(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _demo() {
    return LayoutBuilder(
      builder: (context, box) {
        final size = box.biggest;
        final inner = Rect.fromLTWH(14, 14, size.width - 28, size.height - 28);
        final cw = inner.width / 2, ch = inner.height / 2;
        int? cellAt(Offset p) {
          if (!inner.contains(p)) return null;
          return ((p.dy - inner.top) ~/ ch) * 2 + ((p.dx - inner.left) ~/ cw);
        }

        return GestureDetector(
          onPanStart: (d) {
            if (_solved) return;
            final c = cellAt(d.localPosition);
            if (c == null) return;
            app.audio.pickup();
            setState(() {
              _drag = c;
              _dragDelta = Offset.zero;
            });
          },
          onPanUpdate: (d) {
            if (_drag != null) setState(() => _dragDelta += d.delta);
          },
          onPanEnd: (_) {
            final from = _drag;
            if (from == null) return;
            final center = Offset(inner.left + (from % 2 + 0.5) * cw, inner.top + (from ~/ 2 + 0.5) * ch) + _dragDelta;
            final to = cellAt(center);
            setState(() {
              _drag = null;
              if (to != null && to != from) {
                final t = _board[from];
                _board[from] = _board[to];
                _board[to] = t;
              }
            });
            if (_solved) {
              app.audio.snap();
              _swap.forward(from: 0);
              Future.delayed(const Duration(milliseconds: 350), () {
                if (mounted) app.audio.complete();
              });
            } else {
              app.audio.drop();
            }
          },
          child: Stack(
            children: [
              AnimatedBuilder(
                animation: _swap,
                builder: (context, _) => CustomPaint(
                  size: size,
                  painter: _DemoPainter(
                    image: _image,
                    board: _board,
                    inner: inner,
                    drag: _drag,
                    dragDelta: _dragDelta,
                    shine: _solved ? _swap.value : -1,
                  ),
                ),
              ),
              if (!_solved && _drag == null)
                AnimatedBuilder(
                  animation: _ghost,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform((_ghost.value / 0.7).clamp(0.0, 1.0));
                    final a = Offset(inner.left + cw * 0.5, inner.top + ch * 0.55);
                    final b = Offset(inner.left + cw * 1.5, inner.top + ch * 0.55);
                    final p = Offset.lerp(a, b, t)!;
                    return Positioned(
                      left: p.dx - 12,
                      top: p.dy - 4,
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: _ghost.value > 0.85 ? 0 : 0.9,
                          child: const Icon(
                            Icons.touch_app_rounded,
                            size: 46,
                            color: Colors.white,
                            shadows: [Shadow(blurRadius: 6)],
                          ),
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}

class _DemoPainter extends CustomPainter {
  _DemoPainter({
    required this.image,
    required this.board,
    required this.inner,
    required this.drag,
    required this.dragDelta,
    required this.shine,
  });

  final ui.Image? image;
  final List<int> board;
  final Rect inner;
  final int? drag;
  final Offset dragDelta;
  final double shine;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(18));
    canvas.drawRRect(outer.shift(const Offset(0, 6)), Paint()..color = const Color(0xFFC0640A));
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = ui.Gradient.linear(Offset.zero, Offset(0, size.height), const [
          Color(0xFFFFE27A),
          Color(0xFFFF9410),
        ]),
    );
    canvas.drawRect(inner, Paint()..color = const Color(0xFFFFF4DC));
    final img = image;
    if (img == null) return;
    final cw = inner.width / 2, ch = inner.height / 2;
    final sw = img.width / 2, sh = img.height / 2;
    final solved = shine >= 0;

    void tile(int cell, Offset topLeft, {bool lifted = false}) {
      final t = board[cell];
      final gap = solved ? 0.0 : 3.0;
      final rect = Rect.fromLTWH(topLeft.dx + gap, topLeft.dy + gap, cw - gap * 2, ch - gap * 2);
      final rr = RRect.fromRectAndRadius(rect, Radius.circular(solved ? 0 : 10));
      canvas.drawRRect(
        rr.shift(Offset(0, lifted ? 10 : 3)),
        Paint()..color = Colors.black.withValues(alpha: lifted ? 0.35 : 0.25),
      );
      canvas.save();
      canvas.clipRRect(rr);
      canvas.drawImageRect(
        img,
        Rect.fromLTWH((t % 2) * sw, (t ~/ 2) * sh, sw, sh),
        Rect.fromLTWH(topLeft.dx, topLeft.dy, cw, ch),
        Paint(),
      );
      canvas.restore();
      if (!solved) {
        canvas.drawRRect(
          rr,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Colors.white.withValues(alpha: 0.6),
        );
      }
    }

    for (var c = 0; c < 4; c++) {
      if (c == drag) continue;
      tile(c, Offset(inner.left + (c % 2) * cw, inner.top + (c ~/ 2) * ch));
    }
    if (drag != null) {
      final d = drag!;
      final target = (inner.left + (d % 2 + 0.5) * cw + dragDelta.dx, inner.top + (d ~/ 2 + 0.5) * ch + dragDelta.dy);
      final tc = Offset(target.$1, target.$2);
      if (inner.contains(tc)) {
        final cell = ((tc.dy - inner.top) ~/ ch) * 2 + ((tc.dx - inner.left) ~/ cw);
        if (cell != d) {
          canvas.drawRect(
            Rect.fromLTWH(inner.left + (cell % 2) * cw, inner.top + (cell ~/ 2) * ch, cw, ch).deflate(3),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4
              ..color = AppColors.green,
          );
        }
      }
      tile(
        d,
        Offset(inner.left + (d % 2) * cw, inner.top + (d ~/ 2) * ch) + dragDelta + const Offset(0, -6),
        lifted: true,
      );
    }
    if (solved && shine < 1) {
      final x = inner.left - inner.width * 0.4 + inner.width * 1.8 * shine;
      canvas.save();
      canvas.clipRect(inner);
      canvas.drawRect(
        inner,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(
            Offset(x - 60, inner.top),
            Offset(x + 10, inner.bottom),
            [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.6), Colors.white.withValues(alpha: 0)],
            const [0, 0.5, 1],
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DemoPainter old) => true;
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.text, required this.active, required this.done});

  final String text;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: active ? AppColors.purple : const Color(0xFF123A8C).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? AppColors.yellow : Colors.white.withValues(alpha: 0.35), width: 2),
      ),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: done ? AppColors.green : Colors.white70,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: AppText.display(17))),
        ],
      ),
    );
  }
}
