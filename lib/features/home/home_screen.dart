import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../picture_library/photo_puzzle.dart';
import '../../widgets/ads/watch_ad_button.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Screen 2: main menu with a featured picture and Continue.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListenableBuilder(
                  listenable: app.progress,
                  builder: (context, _) {
                    return LayoutBuilder(
                      builder: (context, box) {
                        final landscape = box.maxWidth > box.maxHeight * 1.1;
                        // Portrait: the picture card shrinks on shorter screens so the
                        // whole menu fits above the banner without scrolling.
                        final cardWidth = landscape ? 460.0 : ((box.maxHeight - 480) * 4 / 3).clamp(220.0, 460.0);
                        final featured = _Featured(save: app.progress.latest, maxWidth: cardWidth);
                        final menu = _Menu(compact: box.maxHeight < 640);
                        if (landscape) {
                          return Column(
                            children: [
                              const _TopBar(),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                                  child: Row(
                                    children: [
                                      Expanded(child: Center(child: featured)),
                                      const SizedBox(width: 24),
                                      Expanded(child: SingleChildScrollView(child: menu)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            const _TopBar(),
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: box.maxHeight - 90),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [featured, const SizedBox(height: 18), menu],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              // Banner below the menu, never over buttons.
              const BannerAdSlot(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final p = app.progress;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 4),
      child: Row(
        children: [
          RoundButton3D(
            icon: Icons.emoji_events_rounded,
            color: AppColors.orange,
            onTap: () => AppRoutes.stats(context),
            tooltip: 'Statistics',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                spacing: 12,
                children: [
                  ListenableBuilder(
                    listenable: app.coins,
                    builder: (context, _) => GestureDetector(
                      onTap: () => AppRoutes.coins(context),
                      child: _Chip(leading: const GoldCoin(size: 30), text: '${app.coins.balance}', plus: true),
                    ),
                  ),
                  _Chip(
                    leading: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.yellow),
                      child: const Icon(Icons.star_rounded, size: 22, color: Colors.white),
                    ),
                    text: '${p.totalStars}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          RoundButton3D(
            icon: Icons.settings_rounded,
            color: AppColors.indigoLight,
            onTap: () => AppRoutes.settings(context),
            tooltip: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.leading, required this.text, this.plus = false});

  final Widget leading;
  final String text;

  /// Shows a small "+" (opens the coin section).
  final bool plus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 4, 14, 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 8),
          Text(text, style: AppText.display(20)),
          if (plus) ...[
            const SizedBox(width: 8),
            Container(
              decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.green),
              child: const Icon(Icons.add_rounded, size: 20, color: Colors.white),
            ),
          ],
        ],
      ),
    );
  }
}

class _Featured extends StatelessWidget {
  const _Featured({required this.save, this.maxWidth = 460});

  final SavedGame? save;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final PictureInfo picture =
        (save != null ? app.catalog.picture(save!.config.pictureId) : null) ?? app.catalog.dailyPicture(DateTime.now());
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PopIn(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedTitle('JIGSAW', size: 40, color: AppColors.cyan),
                  SizedBox(width: 10),
                  OutlinedTitle('PUZZLE', size: 40, color: AppColors.yellow),
                ],
              ),
              OutlinedTitle('CLASSIC 2D', size: 20, color: Colors.white),
            ],
          ),
        ),
        const SizedBox(height: 10),
        PopIn(
          index: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: PictureFrame(
                radius: 22,
                rimWidth: 4,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PictureThumb(picture: picture),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(12, 22, 12, 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    save != null ? 'Unfinished puzzle' : "Today's picture",
                                    style: AppText.body(12, weight: FontWeight.w600, color: AppColors.textDim),
                                  ),
                                  Text(
                                    picture.title,
                                    style: AppText.display(18),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (save != null)
                              Button3D(
                                label: 'CONTINUE ${(save!.percent * 100).round()}%',
                                icon: Icons.play_arrow_rounded,
                                color: AppColors.green,
                                height: 44,
                                fontSize: 15,
                                onTap: () => AppRoutes.resume(context, save!),
                              )
                            else
                              Button3D(
                                label: 'DAILY',
                                icon: Icons.today_rounded,
                                color: AppColors.red,
                                height: 44,
                                fontSize: 15,
                                onTap: () => AppRoutes.daily(context),
                              ),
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
      ],
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final h = compact ? 50.0 : 58.0;
    final gap = compact ? 10.0 : 13.0;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PopIn(
            index: 2,
            child: Row(
              children: [
                Expanded(
                  child: Button3D(
                    label: 'PLAY',
                    icon: Icons.play_arrow_rounded,
                    color: AppColors.green,
                    height: h + 8,
                    onTap: () => AppRoutes.categories(context),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: Button3D(
                    label: 'DAILY',
                    icon: Icons.calendar_today_rounded,
                    color: AppColors.red,
                    height: h + 8,
                    onTap: () => AppRoutes.daily(context),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: gap),
          PopIn(
            index: 3,
            child: Row(
              children: [
                Expanded(
                  child: Button3D(
                    label: 'LEVELS',
                    icon: Icons.stairs_rounded,
                    color: AppColors.orange,
                    height: h + 4,
                    onTap: () => AppRoutes.swapLevels(context),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: ValueListenableBuilder<bool>(
                    valueListenable: PhotoPuzzle.busy,
                    builder: (context, busy, _) => Button3D(
                      label: 'CAMERA',
                      icon: Icons.photo_camera_rounded,
                      color: AppColors.pink,
                      height: h + 4,
                      onTap: busy ? null : () => PhotoPuzzle.start(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: gap),
          PopIn(index: 4, child: WatchAdButton(height: h)),
          SizedBox(height: gap),
          PopIn(
            index: 4,
            child: Row(
              children: [
                Expanded(
                  child: Button3D(
                    label: 'CATEGORIES',
                    icon: Icons.grid_view_rounded,
                    color: AppColors.blue,
                    height: h,
                    fontSize: h * 0.3,
                    onTap: () => AppRoutes.categories(context),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: Button3D(
                    label: 'MY PUZZLES',
                    icon: Icons.collections_rounded,
                    color: AppColors.blue,
                    height: h,
                    fontSize: h * 0.3,
                    onTap: () => AppRoutes.myPuzzles(context),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: gap),
          PopIn(
            index: 5,
            child: Row(
              children: [
                Expanded(
                  child: Button3D(
                    label: 'HOW TO PLAY',
                    icon: Icons.help_rounded,
                    color: AppColors.purple,
                    height: h,
                    fontSize: h * 0.3,
                    onTap: () => AppRoutes.howToPlay(context),
                  ),
                ),
                SizedBox(width: gap),
                Expanded(
                  child: Button3D(
                    label: 'SETTINGS',
                    icon: Icons.tune_rounded,
                    color: AppColors.purple,
                    height: h,
                    fontSize: h * 0.3,
                    onTap: () => AppRoutes.settings(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
