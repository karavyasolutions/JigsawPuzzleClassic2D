import 'package:material_ui/material_ui.dart';

import '../local/local_store.dart';

/// Why the coin balance changed.
enum CoinTxType {
  /// Rewarded video watched to the end (+10).
  rewardedAd,

  /// Preview used while playing (-30).
  previewPurchase,

  /// Hint used while playing (-10).
  hintPurchase,

  /// Old versions paid coins for a finished puzzle. Kept only so old history
  /// lines still load; completing a puzzle never adds coins now.
  puzzleComplete,

  /// Old versions paid coins for a finished level (history only, see above).
  levelComplete,

  /// Locked category picture opened with coins (-100).
  pictureUnlock,
}

/// One line of the coin history.
class CoinTransaction {
  CoinTransaction({
    required this.type,
    required this.amount,
    required this.reason,
    required this.date,
    required this.balanceAfter,
    this.puzzleId,
  });

  final CoinTxType type;

  /// Signed: positive when coins were added, negative when spent.
  final int amount;
  final String reason;
  final String? puzzleId;
  final DateTime date;
  final int balanceAfter;

  int get added => amount > 0 ? amount : 0;
  int get deducted => amount < 0 ? -amount : 0;

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'amount': amount,
    'reason': reason,
    'puzzleId': puzzleId,
    'date': date.toIso8601String(),
    'balanceAfter': balanceAfter,
  };

  static CoinTransaction? fromJson(Map<String, dynamic> j) {
    final type = CoinTxType.values.where((t) => t.name == j['type']).firstOrNull;
    final date = DateTime.tryParse('${j['date']}');
    if (type == null || date == null) return null;
    return CoinTransaction(
      type: type,
      amount: (j['amount'] as num?)?.toInt() ?? 0,
      reason: '${j['reason'] ?? ''}',
      puzzleId: j['puzzleId'] as String?,
      date: date,
      balanceAfter: (j['balanceAfter'] as num?)?.toInt() ?? 0,
    );
  }
}

/// The one place coins are added or spent.
///
/// * Balance is kept in memory and written to local storage on every change,
///   so it survives closing the app and every screen listening sees the new
///   value at once (this is a [ChangeNotifier]).
/// * The balance never goes below zero.
/// * Every change can carry an id ([earn]'s `id`). An id that was already
///   used is refused, so the same rewarded video or the same finished puzzle
///   can never pay twice, even after a double tap or a reopened screen.
/// * Interstitial and banner ads never come through here: they cannot change
///   the balance.
class CoinManager extends ChangeNotifier {
  CoinManager(this._store) {
    _balance = int.tryParse(_store.getString(_balanceKey) ?? '') ?? startBalance;
    _history = (_store.readList(_historyKey) ?? const [])
        .whereType<Map>()
        .map((m) => CoinTransaction.fromJson(m.cast<String, dynamic>()))
        .whereType<CoinTransaction>()
        .toList();
    _ids = (_store.readList(_idsKey) ?? const []).map((e) => '$e').toList();
    _pictures = (_store.readList(_pictureKey) ?? const []).map((e) => '$e').toSet();
  }

  final LocalStore _store;
  static const _balanceKey = 'coins';
  static const _historyKey = 'coin_history_v1';
  static const _idsKey = 'coin_tx_ids_v1';
  static const _pictureKey = 'picture_unlocks_v1';
  static const _maxHistory = 200;
  static const _maxIds = 1000;

  /// Coins a new player starts with.
  static const int startBalance = 100;

  /// Price of one Preview (full picture) while playing.
  static const int previewCost = 30;

  /// Price of one Hint while playing.
  static const int hintCost = 10;

  /// Price of opening a locked category picture.
  static const int pictureCost = 100;

  /// Coins for watching a rewarded video to the end.
  static const int rewardedAdCoins = 10;

  late int _balance;
  late List<CoinTransaction> _history;
  late List<String> _ids;
  late Set<String> _pictures;

  int get balance => _balance;

  /// Newest first.
  List<CoinTransaction> get history => List.unmodifiable(_history.reversed);

  bool hasEnough(int n) => _balance >= n;

  /// True if a change with this id was already made.
  bool wasApplied(String id) => _ids.contains(id);

  /// Adds [amount] coins. Returns false (and changes nothing) if [id] was
  /// already used or [amount] is not positive.
  bool earn(int amount, {required CoinTxType type, required String reason, String? puzzleId, String? id}) {
    if (amount <= 0) return false;
    return _apply(amount, type: type, reason: reason, puzzleId: puzzleId, id: id);
  }

  /// Spends [amount] coins if the player has enough. Returns false (and
  /// changes nothing) if not, or if [id] was already used.
  bool spend(int amount, {required CoinTxType type, required String reason, String? puzzleId, String? id}) {
    if (amount <= 0 || _balance < amount) return false;
    return _apply(-amount, type: type, reason: reason, puzzleId: puzzleId, id: id);
  }

  bool _apply(int delta, {required CoinTxType type, required String reason, String? puzzleId, String? id}) {
    if (id != null && _ids.contains(id)) return false;
    final next = _balance + delta;
    if (next < 0) return false;
    _balance = next;
    _history.add(
      CoinTransaction(
        type: type,
        amount: delta,
        reason: reason,
        puzzleId: puzzleId,
        date: DateTime.now(),
        balanceAfter: next,
      ),
    );
    if (_history.length > _maxHistory) _history.removeRange(0, _history.length - _maxHistory);
    if (id != null) {
      _ids.add(id);
      if (_ids.length > _maxIds) _ids.removeRange(0, _ids.length - _maxIds);
    }
    _persist();
    notifyListeners();
    return true;
  }

  void _persist() {
    _store.setString(_balanceKey, '$_balance');
    _store.writeJson(_historyKey, _history.map((t) => t.toJson()).toList());
    _store.writeJson(_idsKey, _ids);
  }

  // ---- paid helps while playing -------------------------------------------

  /// One look at the full picture: takes [previewCost] coins. Returns false
  /// (and takes nothing) if the player has fewer than [previewCost] coins.
  bool usePreview({String? puzzleId}) =>
      spend(previewCost, type: CoinTxType.previewPurchase, reason: 'Used Preview', puzzleId: puzzleId);

  /// One hint: takes [hintCost] coins. Returns false (and takes nothing) if
  /// the player has fewer than [hintCost] coins.
  bool useHint({String? puzzleId}) =>
      spend(hintCost, type: CoinTxType.hintPurchase, reason: 'Used Hint', puzzleId: puzzleId);

  // ---- locked category pictures ------------------------------------------

  /// True if the player opened this picture with coins.
  bool isPictureBought(String pictureId) => _pictures.contains(pictureId);

  /// Pays [pictureCost] and opens [pictureId] for good. Buying the same
  /// picture again is free. Returns false if there are not enough coins.
  bool buyPicture(String pictureId, {String? title}) {
    if (isPictureBought(pictureId)) return true;
    final paid = spend(
      pictureCost,
      type: CoinTxType.pictureUnlock,
      reason: 'Unlocked picture${title == null ? '' : ': $title'}',
      puzzleId: pictureId,
      id: 'picture:$pictureId',
    );
    if (!paid) return false;
    _pictures.add(pictureId);
    _store.writeJson(_pictureKey, _pictures.toList());
    notifyListeners();
    return true;
  }
}
