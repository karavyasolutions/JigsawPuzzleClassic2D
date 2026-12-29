import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/seeded_random.dart';
import '../../data/app_state.dart';
import '../../game_engine/controllers/puzzle_scoring_manager.dart';
import '../../game_engine/services/audio_service.dart';
import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';
import '../my_puzzles/my_puzzles_screen.dart';

/// Screen 13: finished picture with a shine, stars, time, moves, hints.
class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.record, required this.picture, required this.unlocked});

  final CompletedRecord record;
  final PictureInfo picture;
  final int unlocked;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with TickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
    ..forward();
  late final AnimationController _confetti = AnimationController(vsync: this, duration: const Duration(seconds: 5))
    ..forward();

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < widget.record.stars; i++) {
      Future.delayed(Duration(milliseconds: 650 + i * 260), () {
        if (mounted) app.audio.play(Sfx.star);
      });
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _confetti.dispose();
    super.dispose();
  }

  bool _leaving = false;

  /// Starts another puzzle (same size). The completed puzzle is already
  /// saved and paid; an interstitial may show first (AppRoutes.play).
  void _start(PictureInfo picture) {
    if (_leaving) return;
    _leaving = true;
    final c = widget.record.config;
    AppRoutes.startNew(
      context,
      picture,
      c.difficulty,
      mode: c.mode == GameMode.timed ? GameMode.timed : GameMode.free,
      replace: true,
    ).whenComplete(() => _leaving = false);
  }

  PictureInfo? _nextPicture() {
    final list = app.catalog.picturesOf(widget.picture.categoryId);
    if (list.isEmpty) return null;
    final i = list.indexWhere((p) => p.id == widget.picture.id);
    for (var k = 1; k <= list.length; k++) {
      final p = list[(i + k) % list.length];
      if (app.progress.isUnlocked(p) && app.progress.best(p.id) == null) return p;
    }
    for (var k = 1; k <= list.length; k++) {
      final p = list[(i + k) % list.length];
      if (app.progress.isUnlocked(p)) return p;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.record;
    final next = _nextPicture();
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) AppRoutes.home(context);
      },
      child: Scaffold(
        body: GameBackground(
          // The banner is outside the Stack: confetti must not cover an ad.
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      LayoutBuilder(
                        builder: (context, box) {
                          final landscape = box.maxWidth > box.maxHeight * 1.1;
                          final picture = _picture();
                          final details = _details(r, next);
                          if (landscape) {
                            return Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        _title(),
                                        const SizedBox(height: 10),
                                        Flexible(child: picture),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(child: SingleChildScrollView(child: details)),
                                ],
                              ),
                            );
                          }
                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 480),
                                child: Column(
                                  children: [
                                    _title(),
                                    const SizedBox(height: 14),
                                    picture,
                                    const SizedBox(height: 14),
                                    details,
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      IgnorePointer(
                        child: CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_confetti)),
                      ),
                    ],
                  ),
                ),
                const BannerAdSlot(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _title() => PopIn(
    child: Column(
      children: [
        const FittedBox(
          fit: BoxFit.scaleDown,
          child: OutlinedTitle('CONGRATULATIONS!', size: 40, color: AppColors.green),
        ),
        Text(
          widget.record.config.mode == GameMode.daily ? 'Daily puzzle done!' : widget.picture.title,
          style: AppText.body(15, weight: FontWeight.w600, color: AppColors.textDim),
        ),
      ],
    ),
  );

  Widget _picture() {
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: PictureFrame(
        radius: 20,
        rimWidth: 5,
        rim: AppColors.yellow,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PictureThumb(picture: widget.picture, full: true),
            AnimatedBuilder(
              animation: _intro,
              builder: (context, _) => CustomPaint(painter: _ShinePainter(_intro.value)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _details(CompletedRecord r, PictureInfo? next) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _intro,
          builder: (context, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Transform.translate(
                    offset: Offset(0, i == 1 ? -10 : 0),
                    child: Transform.scale(
                      scale: Curves.elasticOut.transform(((_intro.value - 0.28 - i * 0.12) / 0.4).clamp(0.0, 1.0)),
                      child: Icon(
                        Icons.star_rounded,
                        size: i == 1 ? 76 : 62,
                        color: i < r.stars ? AppColors.yellow : Colors.white.withValues(alpha: 0.15),
                        shadows: [Shadow(color: Colors.black.withValues(alpha: 0.5), offset: const Offset(0, 4))],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Panel3D(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _Stat(icon: Icons.schedule_rounded, label: 'Time', value: formatDuration(r.timeMs)),
              _Stat(icon: Icons.touch_app_rounded, label: 'Moves', value: '${r.moves}'),
              _Stat(icon: Icons.lightbulb_rounded, label: 'Hints', value: '${r.hintsUsed}'),
              _Stat(icon: Icons.grid_on_rounded, label: 'Tiles', value: '${r.config.difficulty.pieceCount}'),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          PuzzleScoringManager.explain(r.config.difficulty),
          textAlign: TextAlign.center,
          style: AppText.body(12, color: AppColors.textFaint),
        ),
        if (widget.unlocked > 0) ...[
          const SizedBox(height: 10),
          PopIn(
            child: Pill(
              text: 'New picture unlocked!',
              icon: Icons.lock_open_rounded,
              color: AppColors.orange,
              fontSize: 15,
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (next != null)
          Button3D(
            label: 'PLAY NEXT PUZZLE',
            icon: Icons.skip_next_rounded,
            color: AppColors.green,
            height: 60,
            width: double.infinity,
            onTap: () => _start(next),
          ),
        const SizedBox(height: 12),
        Button3D(
          label: 'PLAY AGAIN',
          icon: Icons.replay_rounded,
          color: AppColors.orange,
          width: double.infinity,
          onTap: () => _start(widget.picture),
        ),
        const SizedBox(height: 12),
        Button3D(
          label: 'MY PUZZLES',
          icon: Icons.collections_rounded,
          color: AppColors.blue,
          width: double.infinity,
          onTap: () {
            // Finished puzzles are stored automatically; this opens the collection.
            Navigator.of(context).pushAndRemoveUntil(GameRoute(const MyPuzzlesScreen()), (route) => route.isFirst);
          },
        ),
        const SizedBox(height: 12),
        Button3D(
          label: 'HOME',
          icon: Icons.home_rounded,
          color: AppColors.purple,
          width: double.infinity,
          onTap: () => AppRoutes.home(context),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.cyan, size: 22),
        const SizedBox(height: 2),
        Text(value, style: AppText.display(19)),
        Text(
          label,
          style: AppText.body(11.5, weight: FontWeight.w600, color: AppColors.textDim),
        ),
      ],
    );
  }
}

class _ShinePainter extends CustomPainter {
  _ShinePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final p = ((t - 0.1) / 0.6).clamp(0.0, 1.0);
    if (p <= 0 || p >= 1) return;
    final x = -size.width * 0.5 + size.width * 2 * p;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0),
            Colors.white.withValues(alpha: 0.6),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(x - size.width * 0.25, 0, size.width * 0.5, size.height)),
    );
  }

  @override
  bool shouldRepaint(covariant _ShinePainter old) => old.t != t;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.anim) : super(repaint: anim);

  final Animation<double> anim;

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    if (t >= 1) return;
    final r = SeededRandom(99);
    final paint = Paint();
    for (var i = 0; i < 90; i++) {
      final x0 = r.nextDouble() * size.width;
      final delay = r.nextDouble() * 0.35;
      final speed = 0.6 + r.nextDouble() * 0.7;
      final lt = ((t - delay) * speed).clamp(0.0, 1.0);
      if (lt <= 0) continue;
      final y = -20 + lt * (size.height + 40);
      final x = x0 + math.sin(lt * 10 + i) * 30;
      paint.color = AppColors.pieceColors[i % AppColors.pieceColors.length].withValues(alpha: (1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(lt * 12 + i);
      canvas.drawRect(const Rect.fromLTWH(-5, -3, 10, 6), paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => false;
}
