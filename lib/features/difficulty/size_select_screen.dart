import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../models/category_model.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/grid_lines.dart';
import '../../widgets/common/ui_kit.dart';

/// Screen 5: preview with the tile grid, four sizes, Start. Remembers the
/// last chosen size. Timed mode is chosen here too.
class SizeSelectScreen extends StatefulWidget {
  const SizeSelectScreen({super.key, required this.picture});

  final PictureInfo picture;

  @override
  State<SizeSelectScreen> createState() => _SizeSelectScreenState();
}

class _SizeSelectScreenState extends State<SizeSelectScreen> {
  late Difficulty _d = app.progress.lastDifficulty;
  bool _timed = false;

  void _select(Difficulty d) {
    setState(() => _d = d);
    app.progress.setLastDifficulty(d);
  }

  PuzzleConfig get _probe => PuzzleConfig(
    pictureId: widget.picture.id,
    difficulty: _d,
    seed: 0,
    mode: _timed ? GameMode.timed : GameMode.free,
  );

  void _start() {
    final save = app.progress.save(_probe.saveId);
    if (save != null) app.progress.deleteSave(save.id);
    AppRoutes.startNew(context, widget.picture, _d, mode: _timed ? GameMode.timed : GameMode.free, replace: true);
  }

  @override
  Widget build(BuildContext context) {
    final save = app.progress.save(_probe.saveId);
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: 'Choose size', subtitle: widget.picture.title),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final landscape = box.maxWidth > box.maxHeight * 1.1;
                    final preview = _Preview(picture: widget.picture, difficulty: _d);
                    final options = _Options(
                      selected: _d,
                      onSelect: _select,
                      timed: _timed,
                      onTimed: (v) => setState(() => _timed = v),
                    );
                    final buttons = Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (save != null) ...[
                          Button3D(
                            label: 'CONTINUE ${(save.percent * 100).round()}%',
                            icon: Icons.play_arrow_rounded,
                            color: AppColors.blue,
                            height: 58,
                            width: double.infinity,
                            onTap: () => AppRoutes.resume(context, save, replace: true),
                          ),
                          const SizedBox(height: 12),
                        ],
                        Button3D(
                          label: save != null ? 'START NEW' : 'START',
                          icon: Icons.extension_rounded,
                          color: AppColors.green,
                          height: 64,
                          width: double.infinity,
                          onTap: _start,
                        ),
                      ],
                    );
                    if (landscape) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                        child: Row(
                          children: [
                            Expanded(child: Center(child: preview)),
                            const SizedBox(width: 20),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(children: [options, const SizedBox(height: 14), buttons]),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 6, 22, 20),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            children: [
                              preview,
                              const SizedBox(height: 16),
                              options,
                              const SizedBox(height: 18),
                              buttons,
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
}

class _Preview extends StatelessWidget {
  const _Preview({required this.picture, required this.difficulty});

  final PictureInfo picture;
  final Difficulty difficulty;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 300),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: PictureFrame(
          radius: 20,
          rimWidth: 4,
          rim: difficulty.color,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PictureThumb(picture: picture),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: SizedBox.expand(
                  key: ValueKey(difficulty),
                  child: CustomPaint(
                    painter: GridLinesPainter(cols: difficulty.cols, rows: difficulty.rows),
                  ),
                ),
              ),
              Positioned(
                right: 8,
                bottom: 8,
                child: Pill(
                  text: '${difficulty.pieceCount} tiles',
                  icon: Icons.grid_on_rounded,
                  color: difficulty.color,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const _Options({required this.selected, required this.onSelect, required this.timed, required this.onTimed});

  final Difficulty selected;
  final ValueChanged<Difficulty> onSelect;
  final bool timed;
  final ValueChanged<bool> onTimed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final d in Difficulty.values) ...[
          Button3D(
            label: d.label,
            color: d.color,
            height: 60,
            width: double.infinity,
            radius: 18,
            selected: d == selected,
            alignLeft: true,
            onTap: () => onSelect(d),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${d.pieceCount} tiles', style: AppText.display(16)),
                Text(
                  d.helpsText,
                  style: AppText.body(11, weight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        Panel3D(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Column(
            children: [
              _ToggleRow(
                icon: Icons.timer_rounded,
                title: 'Timed challenge',
                subtitle: 'Beat ${formatTarget(selected.targetSeconds)} for 3 stars',
                value: timed,
                onChanged: onTimed,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String formatTarget(int s) => s >= 60 ? '${s ~/ 60} min' : '$s s';
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: AppColors.yellow, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.display(17)),
                Text(subtitle, style: AppText.body(12.5, color: AppColors.textDim)),
              ],
            ),
          ),
          Toggle3D(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
