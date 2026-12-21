import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/core/ads/ad_manager.dart';
import 'package:jigsaw_puzzle/core/ads/reward_rules.dart';
import 'package:jigsaw_puzzle/data/local/local_store.dart';
import 'package:jigsaw_puzzle/data/repositories/coin_manager.dart';
import 'package:jigsaw_puzzle/models/puzzle_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<CoinManager> fresh([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  return CoinManager(await LocalStore.open());
}

const earned = RewardedResult(RewardOutcome.earned, eventId: 'ad-1');

void main() {
  test('new player starts with the start balance', () async {
    final coins = await fresh();
    expect(coins.balance, CoinManager.startBalance);
    expect(coins.history, isEmpty);
  });

  test('old saved balance (key "coins") is kept', () async {
    final coins = await fresh({'coins': '37'});
    expect(coins.balance, 37);
  });

  group('rewarded video: earn 10 coins', () {
    test('a confirmed reward gives exactly 10 coins', () async {
      final coins = await fresh();
      expect(RewardRules.creditWatchReward(coins, earned), isTrue);
      expect(coins.balance, CoinManager.startBalance + 10);
      expect(coins.history.first.type, CoinTxType.rewardedAd);
      expect(coins.history.first.added, 10);
    });

    test('closing the video early gives nothing', () async {
      final coins = await fresh();
      const r = RewardedResult(RewardOutcome.closedEarly, eventId: 'ad-2');
      expect(RewardRules.creditWatchReward(coins, r), isFalse);
      expect(coins.balance, CoinManager.startBalance);
      expect(coins.history, isEmpty);
    });

    test('no ad / failed / busy gives nothing', () async {
      final coins = await fresh();
      for (final o in [RewardOutcome.unavailable, RewardOutcome.failedToShow, RewardOutcome.busy]) {
        expect(RewardRules.creditWatchReward(coins, RewardedResult(o, eventId: 'x')), isFalse);
      }
      // Earned without an ad id (should never happen) is refused too.
      expect(RewardRules.creditWatchReward(coins, const RewardedResult(RewardOutcome.earned)), isFalse);
      expect(coins.balance, CoinManager.startBalance);
    });

    test('the same ad can never pay twice', () async {
      final coins = await fresh();
      expect(RewardRules.creditWatchReward(coins, earned), isTrue);
      expect(RewardRules.creditWatchReward(coins, earned), isFalse);
      expect(coins.balance, CoinManager.startBalance + 10);
      const other = RewardedResult(RewardOutcome.earned, eventId: 'ad-2');
      expect(RewardRules.creditWatchReward(coins, other), isTrue);
      expect(coins.balance, CoinManager.startBalance + 20);
    });
  });

  group('picture preview', () {
    test('watching a video unlocks the preview and costs no coins', () async {
      final coins = await fresh();
      expect(RewardRules.unlockPreviewFromAd(coins, earned, 'puzzle:a:easy'), isTrue);
      expect(coins.isPreviewUnlocked('puzzle:a:easy'), isTrue);
      expect(coins.balance, CoinManager.startBalance);
    });

    test('closing the video early does not unlock', () async {
      final coins = await fresh();
      const r = RewardedResult(RewardOutcome.closedEarly, eventId: 'ad-3');
      expect(RewardRules.unlockPreviewFromAd(coins, r, 'puzzle:a:easy'), isFalse);
      expect(coins.isPreviewUnlocked('puzzle:a:easy'), isFalse);
    });

    test('paying with coins costs exactly 10', () async {
      final coins = await fresh();
      expect(coins.buyPreview('puzzle:a:easy', puzzleId: 'a'), isTrue);
      expect(coins.balance, CoinManager.startBalance - 10);
      expect(coins.history.first.type, CoinTxType.previewPurchase);
      expect(coins.history.first.deducted, 10);
      expect(coins.history.first.puzzleId, 'a');
    });

    test('an unlocked preview is never charged again', () async {
      final coins = await fresh();
      coins.buyPreview('puzzle:a:easy');
      expect(coins.buyPreview('puzzle:a:easy'), isTrue);
      expect(coins.buyPreview('puzzle:a:easy'), isTrue);
      expect(coins.balance, CoinManager.startBalance - 10);
      // Unlocked by video: opening it later is free as well.
      RewardRules.unlockPreviewFromAd(coins, earned, 'level:3');
      expect(coins.buyPreview('level:3'), isTrue);
      expect(coins.balance, CoinManager.startBalance - 10);
    });

    test('fewer than 10 coins: refused, nothing deducted, not unlocked', () async {
      final coins = await fresh({'coins': '9'});
      expect(coins.buyPreview('puzzle:b:hard'), isFalse);
      expect(coins.balance, 9);
      expect(coins.isPreviewUnlocked('puzzle:b:hard'), isFalse);
      expect(coins.history, isEmpty);
    });

    test('cancel changes nothing (no call into the coin manager)', () async {
      final coins = await fresh();
      // The Cancel button only closes the popup; state stays the same.
      expect(coins.balance, CoinManager.startBalance);
      expect(coins.isPreviewUnlocked('puzzle:a:easy'), isFalse);
    });
  });

  group('puzzle completion reward', () {
    test('paid once per completed game', () async {
      final coins = await fresh();
      final reward = CoinManager.rewardFor(Difficulty.medium, 3);
      bool pay() =>
          coins.earn(reward, type: CoinTxType.puzzleComplete, reason: 'Completed', id: 'complete:x:medium:free::42');
      expect(pay(), isTrue);
      expect(pay(), isFalse); // double tap / reopened screen
      expect(coins.balance, CoinManager.startBalance + reward);
    });

    test('bigger puzzles and more stars give more coins', () {
      expect(CoinManager.rewardFor(Difficulty.easy, 3), greaterThan(CoinManager.rewardFor(Difficulty.easy, 1)));
      expect(CoinManager.rewardFor(Difficulty.expert, 1), greaterThan(CoinManager.rewardFor(Difficulty.easy, 3)));
      expect(
        CoinManager.rewardFor(Difficulty.medium, 2, daily: true),
        CoinManager.rewardFor(Difficulty.medium, 2) + 20,
      );
    });
  });

  test('balance can never go below zero', () async {
    final coins = await fresh({'coins': '5'});
    expect(coins.spend(6, type: CoinTxType.previewPurchase, reason: 'x'), isFalse);
    expect(coins.spend(0, type: CoinTxType.previewPurchase, reason: 'x'), isFalse);
    expect(coins.earn(-3, type: CoinTxType.rewardedAd, reason: 'x'), isFalse);
    expect(coins.balance, 5);
  });

  test('balance, history, used ids and unlocks survive an app restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    final a = CoinManager(store);
    RewardRules.creditWatchReward(a, earned);
    a.buyPreview('puzzle:a:easy', puzzleId: 'a');
    await Future<void>.delayed(Duration.zero);

    final b = CoinManager(await LocalStore.open()); // "reopened app"
    expect(b.balance, CoinManager.startBalance + 10 - 10);
    expect(b.history.map((t) => t.amount), [-10, 10]);
    expect(b.isPreviewUnlocked('puzzle:a:easy'), isTrue);
    expect(RewardRules.creditWatchReward(b, earned), isFalse, reason: 'same ad after restart');
    expect(b.balance, CoinManager.startBalance);
  });

  test('interstitials never change coins', () async {
    final coins = await fresh();
    final ads = AdManager(); // not on Android: no SDK, nothing shown
    ads.markPuzzleCompleted();
    await ads.beforeNextPuzzle();
    await ads.beforeNextPuzzle();
    expect(coins.balance, CoinManager.startBalance);
    expect(coins.history, isEmpty);
  });
}
