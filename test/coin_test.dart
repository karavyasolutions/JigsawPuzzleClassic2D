import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/core/ads/ad_manager.dart';
import 'package:jigsaw_puzzle/core/ads/reward_rules.dart';
import 'package:jigsaw_puzzle/data/local/local_store.dart';
import 'package:jigsaw_puzzle/data/repositories/coin_manager.dart';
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

  group('Preview: 30 coins per use', () {
    test('using Preview takes exactly 30 coins', () async {
      final coins = await fresh();
      expect(coins.usePreview(puzzleId: 'a'), isTrue);
      expect(coins.balance, CoinManager.startBalance - 30);
      expect(coins.history.first.type, CoinTxType.previewPurchase);
      expect(coins.history.first.deducted, 30);
      expect(coins.history.first.puzzleId, 'a');
    });

    test('every Preview action is paid once (two uses = 60 coins)', () async {
      final coins = await fresh();
      coins.usePreview();
      coins.usePreview();
      expect(coins.balance, CoinManager.startBalance - 60);
      expect(coins.history.length, 2);
    });

    test('fewer than 30 coins: refused, nothing taken', () async {
      final coins = await fresh({'coins': '29'});
      expect(coins.usePreview(), isFalse);
      expect(coins.balance, 29);
      expect(coins.history, isEmpty);
    });

    test('exactly 30 coins is enough and leaves 0', () async {
      final coins = await fresh({'coins': '30'});
      expect(coins.usePreview(), isTrue);
      expect(coins.balance, 0);
    });
  });

  group('Hint: 10 coins per use', () {
    test('using Hint takes exactly 10 coins', () async {
      final coins = await fresh();
      expect(coins.useHint(puzzleId: 'b'), isTrue);
      expect(coins.balance, CoinManager.startBalance - 10);
      expect(coins.history.first.type, CoinTxType.hintPurchase);
      expect(coins.history.first.deducted, 10);
    });

    test('fewer than 10 coins: refused, nothing taken', () async {
      final coins = await fresh({'coins': '9'});
      expect(coins.useHint(), isFalse);
      expect(coins.balance, 9);
      expect(coins.history, isEmpty);
    });

    test('hints can be bought until the balance runs out, never below 0', () async {
      final coins = await fresh({'coins': '25'});
      expect(coins.useHint(), isTrue);
      expect(coins.useHint(), isTrue);
      expect(coins.useHint(), isFalse);
      expect(coins.balance, 5);
    });
  });

  test('costs: preview 30, hint 10, locked picture 100', () {
    expect(CoinManager.previewCost, 30);
    expect(CoinManager.hintCost, 10);
    expect(CoinManager.pictureCost, 100);
  });

  test('balance can never go below zero', () async {
    final coins = await fresh({'coins': '5'});
    expect(coins.spend(6, type: CoinTxType.previewPurchase, reason: 'x'), isFalse);
    expect(coins.spend(0, type: CoinTxType.previewPurchase, reason: 'x'), isFalse);
    expect(coins.earn(-3, type: CoinTxType.rewardedAd, reason: 'x'), isFalse);
    expect(coins.balance, 5);
  });

  test('balance, history and used ids survive an app restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    final a = CoinManager(store);
    RewardRules.creditWatchReward(a, earned);
    a.usePreview(puzzleId: 'a');
    a.useHint(puzzleId: 'a');
    await Future<void>.delayed(Duration.zero);

    final b = CoinManager(await LocalStore.open()); // "reopened app"
    expect(b.balance, CoinManager.startBalance + 10 - 30 - 10);
    expect(b.history.map((t) => t.amount), [-10, -30, 10]);
    expect(RewardRules.creditWatchReward(b, earned), isFalse, reason: 'same ad after restart');
    expect(b.balance, CoinManager.startBalance - 30);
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
