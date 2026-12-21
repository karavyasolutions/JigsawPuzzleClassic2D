import '../../data/repositories/coin_manager.dart';

/// How a rewarded video ended.
enum RewardOutcome {
  /// The ad SDK confirmed the reward (video watched to the end).
  earned,

  /// The player closed the video before the reward.
  closedEarly,

  /// No video could be loaded (offline, no fill, ads unsupported).
  unavailable,

  /// The video loaded but could not be shown.
  failedToShow,

  /// Another full screen ad is already on screen.
  busy,
}

class RewardedResult {
  const RewardedResult(this.outcome, {this.eventId});

  final RewardOutcome outcome;

  /// Unique id of the ad that was shown. Used so one ad pays only once.
  final String? eventId;

  bool get earned => outcome == RewardOutcome.earned && eventId != null;
}

/// Coin rules for rewarded videos, kept apart from the ad SDK so they can be
/// unit tested. Only a reward confirmed by the SDK ([RewardedResult.earned])
/// ever changes anything.
class RewardRules {
  RewardRules._();

  /// "Watch ad & earn 10 coins": adds exactly [CoinManager.rewardedAdCoins]
  /// once per ad. Returns true if coins were added.
  static bool creditWatchReward(CoinManager coins, RewardedResult r) {
    if (!r.earned) return false;
    return coins.earn(
      CoinManager.rewardedAdCoins,
      type: CoinTxType.rewardedAd,
      reason: 'Watched a rewarded video',
      id: 'ad:${r.eventId}',
    );
  }

  /// "Watch ad – free preview": unlocks the preview without touching coins.
  static bool unlockPreviewFromAd(CoinManager coins, RewardedResult r, String puzzleKey) {
    if (!r.earned) return false;
    coins.unlockPreview(puzzleKey);
    return true;
  }
}
