import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../models/category_model.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/ads/watch_ad_button.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Screen 3: category tiles with preview, name, picture count and unlocks.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Categories', subtitle: 'Choose a theme'),
              const _CoinStrip(),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([app.progress, app.catalog]),
                  builder: (context, _) {
                    final cats = app.catalog.visibleCategories;
                    return LayoutBuilder(
                      builder: (context, box) {
                        final cols = (box.maxWidth / 210).floor().clamp(2, 5);
                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 16,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.92,
                          ),
                          itemCount: cats.length,
                          itemBuilder: (context, i) => PopIn(
                            index: i,
                            child: _CategoryTile(category: cats[i]),
                          ),
                        );
                      },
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

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({required this.category});

  final CategoryInfo category;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.category;
    final pics = app.catalog.picturesOf(c.id);
    final unlocked = pics.where(app.progress.isUnlocked).length;
    final done = pics.where((p) => app.progress.best(p.id) != null).length;
    final isPhotos = c.userPhotos;
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: () {
        app.audio.tap();
        AppRoutes.library(context, c.id);
      },
      child: AnimatedScale(
        scale: _down ? 0.95 : 1,
        duration: const Duration(milliseconds: 110),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: AppColors.darken(c.color, 0.25),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 12, offset: const Offset(0, 7)),
            ],
          ),
          padding: const EdgeInsets.only(bottom: 6),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.lighten(c.color, 0.1), c.color],
              ),
              border: Border.all(color: AppColors.lighten(c.color, 0.25), width: 2),
            ),
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: isPhotos && pics.isEmpty
                        ? Container(
                            decoration: BoxDecoration(
                              color: AppColors.navy2,
                              border: Border.all(color: Colors.white24, width: 2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Icon(Icons.add_photo_alternate_rounded, size: 52, color: AppColors.yellow),
                            ),
                          )
                        : Stack(
                            fit: StackFit.expand,
                            children: [
                              PictureThumb(picture: pics.first),
                              Positioned(
                                right: 6,
                                top: 6,
                                child: Pill(text: '${pics.length}', icon: Icons.image_rounded, color: AppColors.navy),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(c.name, style: AppText.display(18), maxLines: 1),
                ),
                const SizedBox(height: 2),
                Text(
                  isPhotos
                      ? (pics.isEmpty ? 'Add from gallery' : '${pics.length} photos · on device')
                      : '$unlocked/${pics.length} open · $done done',
                  style: AppText.body(12, weight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.85)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Coin balance (opens the coin section) and "watch ad & earn 10 coins".
class _CoinStrip extends StatelessWidget {
  const _CoinStrip();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => AppRoutes.coins(context),
            child: Container(
              height: 48,
              padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: coinGold.withValues(alpha: 0.7), width: 1.5),
              ),
              child: Row(
                children: [
                  const GoldCoin(size: 34),
                  const SizedBox(width: 6),
                  ListenableBuilder(
                    listenable: app.coins,
                    builder: (context, _) => Text('${app.coins.balance}', style: AppText.display(20)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(child: WatchAdButton(height: 50, compact: true)),
        ],
      ),
    );
  }
}
