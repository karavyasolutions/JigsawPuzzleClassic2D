import 'package:material_ui/material_ui.dart';

import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../models/puzzle_model.dart';
import '../local/local_store.dart';

/// In-progress saves, finished puzzles, unlocks, daily streak and the last
/// chosen size. Survives app restarts.
class ProgressRepository extends ChangeNotifier {
  ProgressRepository(this._store) {
    _load();
  }

  final LocalStore _store;
  static const _savesKey = 'saves';
  static const _completedKey = 'completed';
  static const _dailyKey = 'daily';
  static const _lastSizeKey = 'last_size';

  final Map<String, SavedGame> _saves = {};
  final List<CompletedRecord> _completed = [];
  late DailyState daily;

  /// Pictures 1-2 of every category are free; every other picture is opened
  /// with coins (CoinManager.pictureCost each).
  static const int freePictures = 2;

  /// Tells whether a picture was bought with coins (wired to CoinManager).
  bool Function(String pictureId) isBought = _never;
  static bool _never(String _) => false;

  void _load() {
    final saves = _store.readMap(_savesKey) ?? const {};
    for (final e in saves.entries) {
      try {
        _saves[e.key] = SavedGame.fromJson((e.value as Map).cast<String, dynamic>());
      } catch (_) {}
    }
    for (final e in _store.readList(_completedKey) ?? const []) {
      try {
        _completed.add(CompletedRecord.fromJson((e as Map).cast<String, dynamic>()));
      } catch (_) {}
    }
    daily = DailyState.fromJson(_store.readMap(_dailyKey) ?? const {});
  }

  // ---- saves ------------------------------------------------------------------
  SavedGame? save(String id) => _saves[id];

  List<SavedGame> get inProgress => _saves.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  SavedGame? get latest => inProgress.isEmpty ? null : inProgress.first;

  Future<void> saveGame(SavedGame g) async {
    _saves[g.id] = g;
    await _persistSaves();
    notifyListeners();
  }

  Future<void> deleteSave(String id) async {
    if (_saves.remove(id) != null) {
      await _persistSaves();
      notifyListeners();
    }
  }

  Future<void> _persistSaves() =>
      _store.writeJson(_savesKey, {for (final e in _saves.entries) e.key: e.value.toJson()});

  SavedGame? saveForPicture(String pictureId) {
    for (final s in inProgress) {
      if (s.config.pictureId == pictureId && s.config.mode != GameMode.daily) return s;
    }
    return null;
  }

  // ---- completed ----------------------------------------------------------------
  List<CompletedRecord> get completed => List.unmodifiable(_completed.reversed);

  /// Records a finished puzzle. Returns pictures unlocked by it (always 0:
  /// locked pictures are opened with coins).
  Future<int> addCompleted(CompletedRecord r, PictureInfo picture) async {
    _completed.add(r);
    _saves.remove(r.config.saveId);
    if (r.config.mode == GameMode.daily) {
      daily.markCompleted(DateTime.now());
      await _store.writeJson(_dailyKey, daily.toJson());
    }
    await _store.writeJson(_completedKey, _completed.map((e) => e.toJson()).toList());
    await _persistSaves();
    notifyListeners();
    return 0;
  }

  Future<void> deleteCompleted(CompletedRecord r) async {
    _completed.remove(r);
    await _store.writeJson(_completedKey, _completed.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  int completedDistinct(String categoryId) => _completed
      .where((r) => r.config.mode != GameMode.daily && r.config.pictureId.startsWith('${categoryId}_'))
      .map((r) => r.config.pictureId)
      .toSet()
      .length;

  /// Free pictures, bought pictures, and pictures already played (finished
  /// or saved, e.g. from the Daily Puzzle) are open.
  bool isUnlocked(PictureInfo p) {
    if (p.isUserPhoto || p.index < freePictures || isBought(p.id)) return true;
    return best(p.id) != null || saveForPicture(p.id) != null;
  }

  CompletedRecord? best(String pictureId) {
    CompletedRecord? b;
    for (final r in _completed) {
      if (r.config.pictureId != pictureId) continue;
      if (b == null || r.stars > b.stars || (r.stars == b.stars && r.timeMs < b.timeMs)) b = r;
    }
    return b;
  }

  // ---- stats ----------------------------------------------------------------------
  int get totalStars => _completed.fold(0, (a, r) => a + r.stars);
  int get totalCompleted => _completed.length;
  int get totalPlayMs => _completed.fold(0, (a, r) => a + r.timeMs);
  int completedFor(Difficulty d) => _completed.where((r) => r.config.difficulty == d).length;
  int? bestTimeFor(Difficulty d) {
    final list = _completed.where((r) => r.config.difficulty == d).map((r) => r.timeMs);
    return list.isEmpty ? null : list.reduce((a, b) => a < b ? a : b);
  }

  // ---- last size --------------------------------------------------------------------
  Difficulty get lastDifficulty => Difficulty.byName(_store.getString(_lastSizeKey));
  Future<void> setLastDifficulty(Difficulty d) => _store.setString(_lastSizeKey, d.name);
}
