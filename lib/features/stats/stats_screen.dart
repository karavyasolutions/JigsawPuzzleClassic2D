import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/seeded_random.dart';
import '../../data/app_state.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Statistics (version 1 feature list): totals, streaks and best times.
class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = app.progress;
    final now = DateTime.now();
    final tiles = [
      _Tile(Icons.extension_rounded, AppColors.green, 'Puzzles solved', '${p.totalCompleted}'),
      _Tile(Icons.star_rounded, AppColors.yellow, 'Stars earned', '${p.totalStars}'),
      _Tile(Icons.local_fire_department_rounded, AppColors.orange, 'Daily streak', '${p.daily.currentStreak(now)}'),
      _Tile(Icons.emoji_events_rounded, AppColors.pink, 'Best streak', '${p.daily.best}'),
      _Tile(Icons.schedule_rounded, AppColors.cyan, 'Time played', formatDuration(p.totalPlayMs)),
      _Tile(Icons.pending_actions_rounded, AppColors.violet, 'In progress', '${p.inProgress.length}'),
    ];
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Statistics'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        children: [
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.55,
                            children: [for (var i = 0; i < tiles.length; i++) PopIn(index: i, child: tiles[i])],
                          ),
                          const SizedBox(height: 18),
                          Panel3D(
                            child: Column(
                              children: [
                                Text('BEST TIMES', style: AppText.display(20, color: AppColors.yellow)),
                                const SizedBox(height: 8),
                                for (final d in Difficulty.values)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 6),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 12,
                                          height: 12,
                                          decoration: BoxDecoration(color: d.color, shape: BoxShape.circle),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            '${d.label} · ${d.pieceCount}',
                                            style: AppText.body(15, weight: FontWeight.w700),
                                          ),
                                        ),
                                        Text(
                                          '${p.completedFor(d)} solved',
                                          style: AppText.body(13, color: AppColors.textDim),
                                        ),
                                        const SizedBox(width: 14),
                                        SizedBox(
                                          width: 70,
                                          child: Text(
                                            p.bestTimeFor(d) == null ? '--:--' : formatDuration(p.bestTimeFor(d)!),
                                            textAlign: TextAlign.right,
                                            style: AppText.display(16, color: AppColors.cyan),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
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

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.color, this.label, this.value);

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Panel3D(
      padding: const EdgeInsets.all(12),
      glow: color,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 26),
              const SizedBox(width: 6),
              Flexible(
                child: FittedBox(child: Text(value, style: AppText.display(26))),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppText.body(13, weight: FontWeight.w600, color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}
