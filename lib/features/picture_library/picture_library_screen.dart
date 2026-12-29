import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../data/repositories/catalog_repository.dart';
import '../../data/repositories/coin_manager.dart';
import '../../game_engine/services/puzzle_image_loader.dart';
import '../../models/category_model.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/ads/ad_flows.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';
import 'photo_puzzle.dart';

/// Screen 4: category tabs, picture thumbnails, locked pictures. Also hosts
/// "My Photos" (pick from the phone gallery; photos stay on the device).
class PictureLibraryScreen extends StatefulWidget {
  const PictureLibraryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<PictureLibraryScreen> createState() => _PictureLibraryScreenState();
}

class _PictureLibraryScreenState extends State<PictureLibraryScreen> {
  late String _cat = widget.categoryId;

  /// Camera or gallery, then the size choice (see [PhotoPuzzle]).
  Future<void> _addPhoto() => PhotoPuzzle.start(context);

  Future<void> _deletePhoto(PictureInfo p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) =>
          _ConfirmDialog(title: 'Remove photo?', message: 'It will be removed from My Photos on this phone.'),
    );
    if (ok == true) {
      PuzzleImageLoader.evict(p.id);
      await app.catalog.deletePhoto(p.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cats = app.catalog.visibleCategories;
    final current = app.catalog.category(_cat);
    final isPhotos = _cat == CatalogRepository.myPhotosId;
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([app.progress, app.catalog]),
            builder: (context, _) {
              final pics = app.catalog.picturesOf(_cat);
              return Column(
                children: [
                  ScreenHeader(
                    title: current?.name ?? 'Pictures',
                    subtitle: isPhotos
                        ? 'Your photos stay on this phone'
                        : '2 free · unlock more with ${CoinManager.pictureCost} coins',
                  ),
                  SizedBox(
                    height: 46,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: cats.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final c = cats[i];
                        final sel = c.id == _cat;
                        return Center(
                          child: Button3D(
                            label: c.name.split(' ').first,
                            color: sel ? AppColors.green : AppColors.indigoLight,
                            height: 40,
                            fontSize: 15,
                            selected: sel,
                            onTap: () => setState(() => _cat = c.id),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final cols = (box.maxWidth / 190).floor().clamp(2, 6);
                        final count = pics.length + (isPhotos ? 1 : 0);
                        return GridView.builder(
                          key: PageStorageKey(_cat),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: 1.08,
                          ),
                          itemCount: count,
                          itemBuilder: (context, i) {
                            if (isPhotos && i == 0) {
                              return ValueListenableBuilder<bool>(
                                valueListenable: PhotoPuzzle.busy,
                                builder: (context, busy, _) => _AddPhotoTile(onTap: _addPhoto, busy: busy),
                              );
                            }
                            final p = pics[isPhotos ? i - 1 : i];
                            return PopIn(
                              index: i % 8,
                              child: _PictureTile(
                                picture: p,
                                onLongPress: p.isUserPhoto ? () => _deletePhoto(p) : null,
                              ),
                            );
                          },
                        );
                      },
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

class _PictureTile extends StatelessWidget {
  const _PictureTile({required this.picture, this.onLongPress});

  final PictureInfo picture;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final unlocked = app.progress.isUnlocked(picture);
    final best = app.progress.best(picture.id);
    final save = app.progress.saveForPicture(picture.id);
    return GestureDetector(
      onLongPress: onLongPress,
      onTap: () {
        if (!unlocked) {
          app.audio.tap();
          unlockPictureWithCoins(context, picture);
          return;
        }
        app.audio.tap();
        AppRoutes.sizeSelect(context, picture);
      },
      child: PictureFrame(
        rim: unlocked ? (best != null ? AppColors.yellow : AppColors.cyan) : const Color(0xFF5A5480),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PictureThumb(picture: picture),
            if (!unlocked)
              Container(
                color: Colors.black.withValues(alpha: 0.55),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.navy.withValues(alpha: 0.8),
                        border: Border.all(color: Colors.white38, width: 2),
                      ),
                      child: const Icon(Icons.lock_rounded, color: Colors.white, size: 26),
                    ),
                    const SizedBox(height: 6),
                    Text('LOCKED', style: AppText.display(15)),
                    const SizedBox(height: 6),
                    CoinBadge(text: '${CoinManager.pictureCost}', size: 14),
                  ],
                ),
              ),
            if (unlocked)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(8, 14, 8, 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.75)],
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          picture.title,
                          style: AppText.body(12.5, weight: FontWeight.w700),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (best != null) StarRow(stars: best.stars, size: 15),
                    ],
                  ),
                ),
              ),
            if (save != null)
              Positioned(
                top: 6,
                left: 6,
                child: Pill(
                  text: '${(save.percent * 100).round()}%',
                  icon: Icons.play_arrow_rounded,
                  color: AppColors.green,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap, required this.busy});

  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: AppColors.navy2,
          border: Border.all(color: AppColors.yellow.withValues(alpha: 0.7), width: 2),
        ),
        child: Center(
          child: busy
              ? const CircularProgressIndicator(color: AppColors.yellow)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.add_a_photo_rounded, size: 46, color: AppColors.yellow),
                    const SizedBox(height: 6),
                    Text('Camera / Photo', style: AppText.display(16)),
                    Text('Long-press to remove', style: AppText.body(11, color: AppColors.textDim)),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ConfirmDialog extends StatelessWidget {
  const _ConfirmDialog({required this.title, required this.message, this.okLabel = 'REMOVE'});

  final String title;
  final String message;
  final String okLabel;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Panel3D(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedTitle(title, size: 26),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.body(15, color: AppColors.textDim),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Button3D(
                    label: 'CANCEL',
                    color: AppColors.indigoLight,
                    height: 48,
                    onTap: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Button3D(
                    label: okLabel,
                    color: AppColors.red,
                    height: 48,
                    onTap: () => Navigator.pop(context, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Re-usable confirm dialog.
Future<bool> confirm(BuildContext context, String title, String message, {String okLabel = 'REMOVE'}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _ConfirmDialog(title: title, message: message, okLabel: okLabel),
    ) ??
    false;

/// Locked picture tapped: asks "Unlock for 100 coins?". Only after YES are
/// the coins taken and the picture opened. Not enough coins: offers a
/// rewarded video to earn more (no coins are taken).
Future<void> unlockPictureWithCoins(BuildContext context, PictureInfo picture) async {
  final yes = await showPictureUnlockDialog(context, picture);
  if (!yes || !context.mounted) return;
  if (app.coins.buyPicture(picture.id, title: picture.title)) {
    app.audio.complete();
    await showGameMessage(
      context,
      title: 'Picture unlocked!',
      message: '"${picture.title}" is open. Have fun!',
      icon: Icons.lock_open_rounded,
      color: AppColors.green,
      okLabel: 'PLAY',
    );
    if (context.mounted) await AppRoutes.sizeSelect(context, picture);
    return;
  }
  app.audio.denied();
  final need = CoinManager.pictureCost - app.coins.balance;
  final watch = await showGameMessage(
    context,
    title: 'Not enough coins!',
    message:
        'You need $need more coins to open this picture. Watch an ad to earn ${CoinManager.rewardedAdCoins} coins.',
    icon: Icons.savings_rounded,
    color: coinGold,
    okLabel: 'LATER',
    actionLabel: 'WATCH AD & EARN',
    actionIcon: Icons.ondemand_video_rounded,
  );
  if (watch && context.mounted) await AdFlows.watchForCoins(context);
}

/// "Unlock Picture?" popup: picture, price, balance, YES / CANCEL.
Future<bool> showPictureUnlockDialog(BuildContext context, PictureInfo picture) async {
  final r = await showDialog<bool>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.6),
    builder: (ctx) => GamePopup(
      icon: Icons.lock_open_rounded,
      iconColor: AppColors.blue,
      title: 'Unlock Picture?',
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 120,
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: PictureThumb(picture: picture),
            ),
          ),
        ),
        const SizedBox(height: 12),
        popupText('Open "${picture.title}" for ${CoinManager.pictureCost} coins?'),
        const SizedBox(height: 6),
        ListenableBuilder(
          listenable: app.coins,
          builder: (context, _) => Text(
            'You have ${app.coins.balance} coins',
            style: AppText.body(13, weight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)),
          ),
        ),
        const SizedBox(height: 18),
        Button3D(
          label: 'YES',
          icon: Icons.check_rounded,
          color: AppColors.green,
          height: 58,
          width: double.infinity,
          trailing: CoinBadge(text: '-${CoinManager.pictureCost}'),
          onTap: () => Navigator.of(ctx).pop(true),
        ),
        const SizedBox(height: 10),
        Button3D(
          label: 'CANCEL',
          icon: Icons.close_rounded,
          color: const Color(0xFF7A72B8),
          height: 46,
          width: double.infinity,
          onTap: () => Navigator.of(ctx).pop(false),
        ),
      ],
    ),
  );
  return r ?? false;
}
