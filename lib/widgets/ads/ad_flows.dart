import 'package:material_ui/material_ui.dart';

import '../../core/ads/reward_rules.dart';
import '../../core/theme/app_theme.dart';
import '../../data/app_state.dart';
import '../../data/repositories/coin_manager.dart';
import 'ad_dialogs.dart';

/// What the player sees around a rewarded video: loading popup, friendly
/// errors, and the result. Coin rules live in [RewardRules].
class AdFlows {
  AdFlows._();

  /// True while a rewarded flow is running (ignores repeated taps).
  static final ValueNotifier<bool> busy = ValueNotifier(false);

  /// Loads (with a cancellable "Loading video" popup) and shows a rewarded
  /// video. Returns null if the player cancelled or nothing could be shown
  /// (the player has already been told why).
  static Future<RewardedResult?> _watch(BuildContext context) async {
    final ads = app.ads;
    if (!ads.rewardedReady) {
      final nav = Navigator.of(context);
      var loadingOpen = true;
      final dialogClosed = showAdLoading(context).then<bool?>((_) {
        loadingOpen = false;
        return null; // closed by the player (Cancel)
      });
      final ok = await Future.any<bool?>([ads.ensureRewardedLoaded(), dialogClosed]);
      if (ok == null) return null; // cancelled: no ad, nothing changes
      if (loadingOpen) {
        loadingOpen = false;
        nav.pop();
      }
      if (!context.mounted) return null;
      if (!ok) {
        await showGameMessage(
          context,
          title: 'No video right now',
          message: 'We could not load a video. Check your internet connection and try again in a moment.',
          icon: Icons.wifi_off_rounded,
          color: AppColors.red,
        );
        return null;
      }
    }
    if (!context.mounted) return null;
    final r = await ads.showRewarded();
    if (!context.mounted) return r;
    switch (r.outcome) {
      case RewardOutcome.earned:
        break;
      case RewardOutcome.closedEarly:
        await showGameMessage(
          context,
          title: 'Video closed early',
          message: 'Watch the whole video to get your reward. You can try again any time.',
          icon: Icons.ondemand_video_rounded,
          color: AppColors.orange,
        );
      case RewardOutcome.unavailable:
      case RewardOutcome.failedToShow:
        await showGameMessage(
          context,
          title: 'No video right now',
          message: 'The video could not be played. Please try again in a moment.',
          icon: Icons.wifi_off_rounded,
          color: AppColors.red,
        );
      case RewardOutcome.busy:
        break;
    }
    return r;
  }

  /// "WATCH AD & EARN 10 COINS". Coins are added only if the SDK confirms
  /// the reward. Returns true if coins were added.
  static Future<bool> watchForCoins(BuildContext context) async {
    if (busy.value) return false;
    busy.value = true;
    try {
      final r = await _watch(context);
      if (r == null || !r.earned) return false;
      final credited = RewardRules.creditWatchReward(app.coins, r);
      if (credited && context.mounted) await showCoinsEarned(context, CoinManager.rewardedAdCoins);
      return credited;
    } finally {
      busy.value = false;
    }
  }

  /// "WATCH AD – FREE PREVIEW". Returns true if the preview was unlocked.
  /// Never touches coins.
  static Future<bool> unlockPreviewWithAd(BuildContext context, String puzzleKey) async {
    if (busy.value) return false;
    busy.value = true;
    try {
      final r = await _watch(context);
      if (r == null) return false;
      return RewardRules.unlockPreviewFromAd(app.coins, r, puzzleKey);
    } finally {
      busy.value = false;
    }
  }

  /// "USE 10 COINS". Checks the balance first; shows the "not enough coins"
  /// message (with a free watch-ad option) if it is too low. Returns true if
  /// the preview is unlocked.
  static Future<bool> unlockPreviewWithCoins(BuildContext context, String puzzleKey, {String? puzzleId}) async {
    if (app.coins.buyPreview(puzzleKey, puzzleId: puzzleId)) return true;
    if (!context.mounted) return false;
    app.audio.denied();
    final watch = await showGameMessage(
      context,
      title: 'Not enough coins!',
      message: 'Not enough coins! Watch an advertisement to unlock your preview for free.',
      icon: Icons.monetization_on_rounded,
      color: coinGold,
      okLabel: 'LATER',
      actionLabel: 'WATCH AD – FREE',
      actionIcon: Icons.ondemand_video_rounded,
    );
    if (!watch || !context.mounted) return false;
    return unlockPreviewWithAd(context, puzzleKey);
  }
}
