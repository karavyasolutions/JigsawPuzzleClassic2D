import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/data/local/local_store.dart';
import 'package:jigsaw_puzzle/data/repositories/coin_manager.dart';
import 'package:jigsaw_puzzle/data/repositories/progress_repository.dart';
import 'package:jigsaw_puzzle/models/category_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

PictureInfo pic(int i) => PictureInfo(id: 'animals_$i', categoryId: 'animals', title: 'Pic $i', index: i);

Future<(CoinManager, ProgressRepository)> fresh([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await LocalStore.open();
  final coins = CoinManager(store);
  final progress = ProgressRepository(store)..isBought = coins.isPictureBought;
  return (coins, progress);
}

void main() {
  test('only the first 2 pictures of a category are free', () async {
    final (_, progress) = await fresh();
    expect(progress.isUnlocked(pic(0)), isTrue);
    expect(progress.isUnlocked(pic(1)), isTrue);
    for (var i = 2; i < 8; i++) {
      expect(progress.isUnlocked(pic(i)), isFalse, reason: 'picture $i');
    }
  });

  test('unlocking a picture takes exactly 100 coins and opens it', () async {
    final (coins, progress) = await fresh({'coins': '150'});
    expect(coins.buyPicture('animals_4', title: 'Pic 4'), isTrue);
    expect(coins.balance, 50);
    expect(progress.isUnlocked(pic(4)), isTrue);
    expect(progress.isUnlocked(pic(5)), isFalse);
    expect(coins.history.first.type, CoinTxType.pictureUnlock);
    expect(coins.history.first.amount, -100);
  });

  test('an unlocked picture is never charged twice', () async {
    final (coins, _) = await fresh({'coins': '300'});
    coins.buyPicture('animals_4');
    coins.buyPicture('animals_4');
    expect(coins.balance, 200);
  });

  test('not enough coins: refused, nothing taken, still locked', () async {
    final (coins, progress) = await fresh({'coins': '99'});
    expect(coins.buyPicture('animals_3'), isFalse);
    expect(coins.balance, 99);
    expect(progress.isUnlocked(pic(3)), isFalse);
  });

  test('bought pictures stay open after a restart', () async {
    final (coins, _) = await fresh({'coins': '100'});
    coins.buyPicture('animals_6');
    await Future<void>.delayed(Duration.zero);
    final prefs = await SharedPreferences.getInstance();
    final saved = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
    final (coins2, progress2) = await fresh(saved);
    expect(coins2.balance, 0);
    expect(progress2.isUnlocked(pic(6)), isTrue);
  });
}
