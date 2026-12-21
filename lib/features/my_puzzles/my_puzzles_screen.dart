import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/seeded_random.dart';
import '../../data/app_state.dart';
import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';
import '../picture_library/picture_library_screen.dart' show confirm;

/// Screen 14: in-progress and completed puzzles; resume, replay, delete.
class MyPuzzlesScreen extends StatefulWidget {
  const MyPuzzlesScreen({super.key});

  @override
  State<MyPuzzlesScreen> createState() => _MyPuzzlesScreenState();
}

class _MyPuzzlesScreenState extends State<MyPuzzlesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: app.progress,
            builder: (context, _) {
              final saves = app.progress.inProgress
                  .where((s) => app.catalog.picture(s.config.pictureId) != null)
                  .toList();
              final done = app.progress.completed
                  .where((r) => app.catalog.picture(r.config.pictureId) != null)
                  .toList();
              return Column(
                children: [
                  const ScreenHeader(title: 'My Puzzles'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Button3D(
                            label: 'IN PROGRESS (${saves.length})',
                            color: _tab == 0 ? AppColors.green : AppColors.indigoLight,
                            selected: _tab == 0,
                            height: 46,
                            fontSize: 15,
                            onTap: () => setState(() => _tab = 0),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Button3D(
                            label: 'COMPLETED (${done.length})',
                            color: _tab == 1 ? AppColors.green : AppColors.indigoLight,
                            selected: _tab == 1,
                            height: 46,
                            fontSize: 15,
                            onTap: () => setState(() => _tab = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: (_tab == 0 ? saves.isEmpty : done.isEmpty)
                        ? _Empty(
                            text: _tab == 0
                                ? 'No unfinished puzzles.\nStart one from Play!'
                                : 'Finished puzzles appear here.',
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: _tab == 0 ? saves.length : done.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (context, i) => PopIn(
                              index: i % 8,
                              child: _tab == 0 ? _SaveCard(save: saves[i]) : _DoneCard(record: done[i]),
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

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.extension_rounded, size: 72, color: AppColors.textFaint.withValues(alpha: 0.6)),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppText.body(16, weight: FontWeight.w600, color: AppColors.textDim),
          ),
          const SizedBox(height: 18),
          Button3D(
            label: 'PLAY',
            icon: Icons.play_arrow_rounded,
            color: AppColors.green,
            width: 200,
            onTap: () => AppRoutes.categories(context),
          ),
        ],
      ),
    );
  }
}

String _ago(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'just now';
  if (d.inHours < 1) return '${d.inMinutes} min ago';
  if (d.inDays < 1) return '${d.inHours} h ago';
  if (d.inDays == 1) return 'yesterday';
  return '${d.inDays} days ago';
}

class _Card extends StatelessWidget {
  const _Card({required this.picture, required this.title, required this.lines, required this.actions, this.badge});

  final PictureInfo picture;
  final String title;
  final List<Widget> lines;
  final List<Widget> actions;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Panel3D(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          SizedBox(
            width: 112,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: PictureFrame(
                radius: 14,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PictureThumb(picture: picture),
                    if (badge != null) Positioned(left: 4, top: 4, child: badge!),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.display(17), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                ...lines,
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 6, children: actions),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SaveCard extends StatelessWidget {
  const _SaveCard({required this.save});

  final SavedGame save;

  @override
  Widget build(BuildContext context) {
    final picture = app.catalog.picture(save.config.pictureId)!;
    final d = save.config.difficulty;
    return _Card(
      picture: picture,
      title: save.config.mode == GameMode.daily ? 'Daily · ${picture.title}' : picture.title,
      badge: Pill(text: '${d.pieceCount}', icon: Icons.extension_rounded, color: d.color),
      lines: [
        Row(
          children: [
            Text('In progress · ', style: AppText.body(13, weight: FontWeight.w600)),
            Text(
              '${(save.percent * 100).round()}% done',
              style: AppText.body(13, weight: FontWeight.w700, color: AppColors.cyan),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: save.percent,
            minHeight: 7,
            backgroundColor: Colors.black26,
            color: AppColors.green,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${formatDuration(save.elapsedMs)} played · ${_ago(save.updatedAt)}',
          style: AppText.body(12, color: AppColors.textDim),
        ),
      ],
      actions: [
        Button3D(
          label: 'RESUME',
          icon: Icons.play_arrow_rounded,
          color: AppColors.green,
          height: 38,
          fontSize: 13,
          onTap: () => AppRoutes.resume(context, save),
        ),
        Button3D(
          label: '',
          icon: Icons.delete_rounded,
          color: AppColors.red,
          height: 38,
          width: 46,
          fontSize: 14,
          onTap: () async {
            if (await confirm(
              context,
              'Delete puzzle?',
              'Your progress on this puzzle will be lost.',
              okLabel: 'DELETE',
            )) {
              app.progress.deleteSave(save.id);
            }
          },
        ),
      ],
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard({required this.record});

  final CompletedRecord record;

  @override
  Widget build(BuildContext context) {
    final picture = app.catalog.picture(record.config.pictureId)!;
    final d = record.config.difficulty;
    return _Card(
      picture: picture,
      title: picture.title,
      badge: Pill(text: '${d.pieceCount}', icon: Icons.extension_rounded, color: d.color),
      lines: [
        Row(
          children: [
            Text('Completed · ', style: AppText.body(13, weight: FontWeight.w600)),
            Text(
              formatDuration(record.timeMs),
              style: AppText.body(13, weight: FontWeight.w700, color: AppColors.cyan),
            ),
            const SizedBox(width: 8),
            StarRow(stars: record.stars, size: 16),
          ],
        ),
        Text(
          '${record.moves} moves · ${record.hintsUsed} hints · ${_ago(record.completedAt)}',
          style: AppText.body(12, color: AppColors.textDim),
        ),
      ],
      actions: [
        Button3D(
          label: 'REPLAY',
          icon: Icons.replay_rounded,
          color: AppColors.blue,
          height: 38,
          fontSize: 13,
          onTap: () => AppRoutes.startNew(
            context,
            picture,
            d,
            mode: record.config.mode == GameMode.timed ? GameMode.timed : GameMode.free,
          ),
        ),
        Button3D(
          label: '',
          icon: Icons.delete_rounded,
          color: AppColors.red,
          height: 38,
          width: 46,
          onTap: () async {
            if (await confirm(context, 'Remove record?', 'This finished puzzle will be removed from My Puzzles.')) {
              app.progress.deleteCompleted(record);
            }
          },
        ),
      ],
    );
  }
}
