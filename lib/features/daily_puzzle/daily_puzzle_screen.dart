import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/seeded_random.dart';
import '../../data/app_state.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/grid_lines.dart';
import '../../widgets/common/ui_kit.dart';

/// Screen 15: one new picture a day (chosen from the local date, offline),
/// 48 pieces, with a streak and the last 7 days of history.
class DailyPuzzleScreen extends StatelessWidget {
  const DailyPuzzleScreen({super.key});

  static const Difficulty difficulty = Difficulty.medium;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: app.progress,
            builder: (context, _) {
              final now = DateTime.now();
              final key = dateKey(now);
              final picture = app.catalog.dailyPicture(now);
              final daily = app.progress.daily;
              final done = daily.isDone(key);
              final streak = daily.currentStreak(now);
              final save = app.progress.save('daily_$key');
              return Column(
                children: [
                  ScreenHeader(title: 'Daily Puzzle', subtitle: prettyDate(now)),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Column(
                            children: [
                              PopIn(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxHeight: 300),
                                  child: AspectRatio(
                                    aspectRatio: 3 / 4,
                                    child: PictureFrame(
                                      radius: 20,
                                      rimWidth: 4,
                                      rim: done ? AppColors.yellow : AppColors.red,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          PictureThumb(picture: picture),
                                          if (!done)
                                            CustomPaint(
                                              painter: GridLinesPainter(cols: difficulty.cols, rows: difficulty.rows),
                                            ),
                                          if (done)
                                            Center(
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                                decoration: BoxDecoration(
                                                  color: AppColors.navy.withValues(alpha: 0.8),
                                                  borderRadius: BorderRadius.circular(20),
                                                  border: Border.all(color: AppColors.yellow, width: 2),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(Icons.check_circle_rounded, color: AppColors.green),
                                                    const SizedBox(width: 6),
                                                    Text('DONE TODAY', style: AppText.display(18)),
                                                  ],
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(picture.title, style: AppText.display(22)),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Pill(
                                    text: '${difficulty.pieceCount} tiles',
                                    icon: Icons.grid_on_rounded,
                                    color: AppColors.blue,
                                    fontSize: 14,
                                  ),
                                  const SizedBox(width: 8),
                                  Pill(
                                    text: 'Streak: $streak ${streak == 1 ? 'day' : 'days'}',
                                    icon: Icons.local_fire_department_rounded,
                                    color: AppColors.orange,
                                    fontSize: 14,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _History(now: now),
                              const SizedBox(height: 18),
                              if (save != null)
                                Button3D(
                                  label: 'CONTINUE ${(save.percent * 100).round()}%',
                                  icon: Icons.play_arrow_rounded,
                                  color: AppColors.green,
                                  height: 62,
                                  width: double.infinity,
                                  onTap: () => AppRoutes.resume(context, save),
                                )
                              else
                                Button3D(
                                  label: done ? 'PLAY AGAIN' : 'START',
                                  icon: Icons.play_arrow_rounded,
                                  color: AppColors.green,
                                  height: 62,
                                  width: double.infinity,
                                  onTap: () => AppRoutes.startNew(
                                    context,
                                    picture,
                                    difficulty,
                                    mode: GameMode.daily,
                                    dailyDate: key,
                                  ),
                                ),
                              const SizedBox(height: 12),
                              Button3D(
                                label: 'BACK',
                                color: AppColors.purple,
                                width: double.infinity,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Best streak: ${daily.best} · ${daily.history.length} daily puzzles solved',
                                style: AppText.body(13, color: AppColors.textDim),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const BannerAdSlot(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.now});

  final DateTime now;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final today = DateTime(now.year, now.month, now.day);
    return Panel3D(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 6; i >= 0; i--)
            Builder(
              builder: (context) {
                final d = today.subtract(Duration(days: i));
                final done = app.progress.daily.isDone(dateKey(d));
                final isToday = i == 0;
                return Column(
                  children: [
                    Text(
                      _days[d.weekday - 1],
                      style: AppText.body(
                        12,
                        weight: FontWeight.w700,
                        color: isToday ? AppColors.yellow : AppColors.textDim,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? AppColors.green : Colors.black.withValues(alpha: 0.3),
                        border: Border.all(color: isToday ? AppColors.yellow : Colors.white24, width: 2),
                      ),
                      child: Center(
                        child: done
                            ? const Icon(Icons.check_rounded, size: 20, color: Colors.white)
                            : Text('${d.day}', style: AppText.body(13, weight: FontWeight.w700)),
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
