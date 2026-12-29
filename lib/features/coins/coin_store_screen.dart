import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../data/repositories/coin_manager.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/ads/watch_ad_button.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/common/game_background.dart';
import '../../widgets/common/ui_kit.dart';

/// Coin section: balance, "watch ad & earn 10 coins", how coins work and
/// the coin history.
class CoinStoreScreen extends StatelessWidget {
  const CoinStoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GameBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(title: 'Coins', subtitle: 'Earn and spend coins'),
              Expanded(
                child: ListenableBuilder(
                  listenable: app.coins,
                  builder: (context, _) {
                    final history = app.coins.history;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: _BalanceCard(balance: app.coins.balance),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: const WatchAdButton(height: 64),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const _HowItWorks(),
                        const SizedBox(height: 18),
                        Text('HISTORY', style: AppText.display(20)),
                        const SizedBox(height: 8),
                        if (history.isEmpty)
                          Panel3D(
                            child: Text(
                              'No coin activity yet.',
                              textAlign: TextAlign.center,
                              style: AppText.body(15, color: AppColors.textDim),
                            ),
                          )
                        else
                          for (final t in history.take(60)) ...[_TxRow(tx: t), const SizedBox(height: 8)],
                      ],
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance});

  final int balance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3D8BFF), Color(0xFF6A45D6)],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.4), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          const GoldCoin(size: 72),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR COINS',
                  style: AppText.body(14, weight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: balance.toDouble()),
                  duration: const Duration(milliseconds: 600),
                  builder: (context, v, _) =>
                      FittedBox(fit: BoxFit.scaleDown, child: OutlinedTitle('${v.round()}', size: 44)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    Widget row(IconData icon, Color c, String text, String value, Color vc) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(shape: BoxShape.circle, color: c),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: AppText.body(15, weight: FontWeight.w600)),
          ),
          Text(value, style: AppText.display(17, color: vc)),
        ],
      ),
    );
    return Panel3D(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HOW COINS WORK', style: AppText.display(18)),
          const SizedBox(height: 6),
          row(
            Icons.ondemand_video_rounded,
            AppColors.red,
            'Watch a whole video',
            '+${CoinManager.rewardedAdCoins}',
            AppColors.green,
          ),
          row(
            Icons.visibility_rounded,
            AppColors.violet,
            'Use Preview (see the full picture)',
            '-${CoinManager.previewCost}',
            AppColors.red,
          ),
          row(
            Icons.lightbulb_rounded,
            const Color(0xFFF2A81D),
            'Use Hint (fixes tiles for you)',
            '-${CoinManager.hintCost}',
            AppColors.red,
          ),
          row(
            Icons.lock_open_rounded,
            AppColors.blue,
            'Open a locked picture (2 free in every category)',
            '-${CoinManager.pictureCost}',
            AppColors.red,
          ),
        ],
      ),
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx});

  final CoinTransaction tx;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (tx.type) {
      CoinTxType.rewardedAd => (Icons.ondemand_video_rounded, AppColors.red),
      CoinTxType.previewPurchase => (Icons.visibility_rounded, AppColors.violet),
      CoinTxType.hintPurchase => (Icons.lightbulb_rounded, const Color(0xFFF2A81D)),
      CoinTxType.puzzleComplete => (Icons.extension_rounded, AppColors.green),
      CoinTxType.levelComplete => (Icons.stairs_rounded, AppColors.orange),
      CoinTxType.pictureUnlock => (Icons.lock_open_rounded, AppColors.blue),
    };
    final picture = tx.puzzleId == null ? null : app.catalog.picture(tx.puzzleId!);
    final d = tx.date;
    String two(int n) => n.toString().padLeft(2, '0');
    final when = '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
    final plus = tx.amount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(15, weight: FontWeight.w700),
                ),
                Text(
                  [when, ?picture?.title].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(12, color: AppColors.textDim),
                ),
              ],
            ),
          ),
          Text(
            plus ? '+${tx.amount}' : '${tx.amount}',
            style: AppText.display(20, color: plus ? AppColors.green : AppColors.red),
          ),
        ],
      ),
    );
  }
}
