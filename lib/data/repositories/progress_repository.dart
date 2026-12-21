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

  /// Pictures 1-4 of every category are open; each finished picture in a
  /// category unlocks one more (plan: "unlock pictures by finishing puzzles").
  static const int freePictures = 4;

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

  /// Records a finished puzzle. Returns pictures unlocked by it (count).
  Future<int> addCompleted(CompletedRecord r, PictureInfo picture) async {
    final before = completedDistinct(picture.categoryId);
    _completed.add(r);
    _saves.remove(r.config.saveId);
    if (r.config.mode == GameMode.daily) {
      daily.markCompleted(DateTime.now());
      await _store.writeJson(_dailyKey, daily.toJson());
    }
    await _store.writeJson(_completedKey, _completed.map((e) => e.toJson()).toList());
    await _persistSaves();
    notifyListeners();
    return completedDistinct(picture.categoryId) - before;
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

  bool isUnlocked(PictureInfo p) {
    if (p.isUserPhoto) return true;
    return p.index < freePictures || completedDistinct(p.categoryId) >= p.index - freePictures + 1;
  }

  /// How many more puzzles must be finished in the category to unlock [p].
  int puzzlesToUnlock(PictureInfo p) => (p.index - freePictures + 1 - completedDistinct(p.categoryId)).clamp(0, 999);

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
