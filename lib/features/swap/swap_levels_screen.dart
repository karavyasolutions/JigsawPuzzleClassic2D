import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../data/repositories/swap_repository.dart';
import '../../game_engine/swap/swap_engine.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Level list for Swap Puzzle. Finish a level to open the next one.
class SwapLevelsScreen extends StatefulWidget {
  const SwapLevelsScreen({super.key});

  @override
  State<SwapLevelsScreen> createState() => _SwapLevelsScreenState();
}

class _SwapLevelsScreenState extends State<SwapLevelsScreen> {
  Future<void> _open(int level) async {
    await AppRoutes.playLevel(context, level);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final total = SwapRepository.levelCount;
    final unlocked = app.swap.unlocked.clamp(1, total);
    return Scaffold(
      body: GameBackground(
        bright: true,
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Levels', subtitle: 'Grids grow as you go'),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: Row(
                  children: [
                    Pill(
                      text: '${app.swap.totalStars} / ${total * 3}',
                      icon: Icons.star_rounded,
                      color: const Color(0xFF123A8C),
                      fontSize: 15,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Button3D(
                        label: 'PLAY LEVEL $unlocked',
                        icon: Icons.play_arrow_rounded,
                        color: AppColors.green,
                        height: 56,
                        onTap: () => _open(unlocked),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 130,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: total,
                  itemBuilder: (context, i) {
                    final level = i + 1;
                    return _LevelTile(
                      level: level,
                      open: level <= unlocked,
                      current: level == unlocked,
                      stars: app.swap.starsOf(level),
                      onTap: () => level <= unlocked ? _open(level) : app.audio.denied(),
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

class _LevelTile extends StatelessWidget {
  const _LevelTile({
    required this.level,
    required this.open,
    required this.current,
    required this.stars,
    required this.onTap,
  });

  final int level;
  final bool open;
  final bool current;
  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (c, r) = SwapLevels.gridFor(level);
    final color = !open ? const Color(0xFF5C6AA8) : (current ? AppColors.orange : AppColors.blue);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.darken(color, 0.2),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 5)),
            if (current) BoxShadow(color: AppColors.yellow.withValues(alpha: 0.7), blurRadius: 16),
          ],
        ),
        padding: const EdgeInsets.only(bottom: 5),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.lighten(color, 0.12), color],
            ),
            border: Border.all(
              color: current ? Colors.white : AppColors.lighten(color, 0.25),
              width: current ? 3 : 1.5,
            ),
          ),
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: open
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            PictureThumb(picture: SwapRepository.pictureFor(level)),
                            if (stars == 0)
                              Container(
                                color: Colors.black.withValues(alpha: 0.25),
                                alignment: Alignment.center,
                                child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34),
                              ),
                          ],
                        )
                      : Container(
                          color: const Color(0xFF3B4680),
                          alignment: Alignment.center,
                          child: const Icon(Icons.lock_rounded, color: Colors.white70, size: 30),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('$level', style: AppText.display(20)),
                  const SizedBox(width: 6),
                  Text(
                    '${c}x$r',
                    style: AppText.body(11, weight: FontWeight.w700, color: Colors.white70),
                  ),
                ],
              ),
              StarRow(stars: stars, size: 14),
            ],
          ),
        ),
      ),
    );
  }
}
