import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';
import '../home/home_screen.dart';
import '../tutorial/how_to_play_screen.dart';

/// Screen 1: logo, four pieces flying in and snapping together, loading bar.
/// Loads saves, settings and the picture list, then opens Home (How to Play
/// first on the very first launch).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
    ..forward();

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final started = DateTime.now();
    await app.init();
    final wait = const Duration(milliseconds: 2600) - DateTime.now().difference(started);
    if (wait > Duration.zero) await Future<void>.delayed(wait);
    if (!mounted) return;
    final first = !app.settings.seenTutorial;
    Navigator.of(context)
        .pushReplacement(GameRoute(first ? const HowToPlayScreen(firstLaunch: true) : const HomeScreen()));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              final logo = Curves.elasticOut.transform(((t - 0.05) / 0.5).clamp(0.0, 1.0));
              return Column(
                children: [
                  const Spacer(flex: 2),
                  Transform.scale(
                    scale: 0.4 + 0.6 * logo,
                    child: Opacity(
                      opacity: logo.clamp(0.0, 1.0),
                      child: const Column(
                        children: [
                          OutlinedTitle('JIGSAW', size: 64, color: AppColors.cyan),
                          OutlinedTitle('PUZZLE', size: 54, color: AppColors.yellow),
                          SizedBox(height: 6),
                          OutlinedTitle('CLASSIC 2D', size: 30, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: ((t - 0.4) / 0.3).clamp(0.0, 1.0),
                    child: Text(
                      'Drag, snap and complete',
                      style: AppText.body(17, weight: FontWeight.w600, color: AppColors.textDim),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(width: 220, height: 200, child: CustomPaint(painter: _AssemblePainter(t))),
                  const Spacer(flex: 2),
                  _LoadingBar(progress: t),
                  const SizedBox(height: 12),
                  Text(
                    'Loading...',
                    style: AppText.body(15, weight: FontWeight.w600, color: AppColors.textDim),
                  ),
                  const SizedBox(height: 36),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LoadingBar extends StatelessWidget {
  const _LoadingBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 18,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.panelBorder, width: 1.5),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: Curves.easeInOut.transform(progress.clamp(0.0, 1.0)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: const LinearGradient(colors: [AppColors.cyan, AppColors.green]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Four colourful pieces fly in from the corners and lock into a 2x2 block.
class _AssemblePainter extends CustomPainter {
  _AssemblePainter(this.t);

  final double t;

  static const _tabs = [
    [0, 1, -1, 0],
    [0, 0, 1, -1],
    [1, -1, 0, 0],
    [-1, 0, 0, 1],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) * 0.42;
    final center = size.center(Offset.zero);
    final targets = [
      center + Offset(-s / 2, -s / 2),
      center + Offset(s / 2, -s / 2),
      center + Offset(-s / 2, s / 2),
      center + Offset(s / 2, s / 2),
    ];
    final starts = [
      Offset(-s, -s * 1.5),
      Offset(size.width + s, -s),
      Offset(-s * 1.2, size.height + s),
      Offset(size.width + s, size.height + s * 1.2),
    ];
    const colors = [AppColors.red, AppColors.blue, AppColors.yellow, AppColors.green];
    for (var i = 0; i < 4; i++) {
      final local = ((t - 0.15 - i * 0.12) / 0.4).clamp(0.0, 1.0);
      final e = Curves.easeOutBack.transform(local);
      final pos = Offset.lerp(starts[i], targets[i], e)!;
      final rot = (1 - e) * (i.isEven ? 2.5 : -2.5);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(rot);
      final path = miniPiecePath(s, tabs: _tabs[i]);
      canvas.drawPath(path.shift(const Offset(0, 6)), Paint()..color = Colors.black.withValues(alpha: 0.35));
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.lighten(colors[i], 0.12), colors[i], AppColors.darken(colors[i], 0.1)],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: s * 0.7)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Colors.white.withValues(alpha: 0.85),
      );
      canvas.restore();
    }
    // Snap flash once assembled.
    final flash = ((t - 0.78) / 0.2).clamp(0.0, 1.0);
    if (flash > 0 && flash < 1) {
      canvas.drawCircle(
        center,
        s * (0.6 + flash * 1.2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6 * (1 - flash)
          ..color = AppColors.yellow.withValues(alpha: 1 - flash),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AssemblePainter old) => old.t != t;
}
