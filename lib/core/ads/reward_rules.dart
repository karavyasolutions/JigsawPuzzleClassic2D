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

/// Why no rewarded video could be loaded.
enum NoVideoReason {
  /// The phone could not reach the ad server.
  offline,

  /// Connected, but there is no video to show (no fill, too slow, other).
  noVideo;

  /// Sorts a Google Mobile Ads (Android) load error. Code 2 is a network
  /// error; without DNS the SDK reports code 0 with a "connecting" message.
  static NoVideoReason fromLoadError(int code, String message) {
    final m = message.toLowerCase();
    final network = code == 2 || m.contains('unable to resolve host') || m.contains('connecting to ad server');
    return network ? offline : noVideo;
  }

  /// Text for the "no video" popup.
  String get playerMessage => switch (this) {
    offline => 'We could not load a video. Check your internet connection and try again in a moment.',
    noVideo => 'No video is available right now. Please try again later.',
  };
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
}
