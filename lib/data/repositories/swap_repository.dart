import '../../models/category_model.dart';
import '../app_state.dart';
import '../local/local_store.dart';

/// Saved state of an unfinished swap level.
class SwapSave {
  SwapSave({required this.level, required this.board, required this.moves, required this.hintsUsed});

  final int level;
  final List<int> board;
  final int moves;
  final int hintsUsed;

  Map<String, dynamic> toJson() => {'level': level, 'board': board, 'moves': moves, 'hints': hintsUsed};

  static SwapSave? fromJson(Map<String, dynamic>? j) {
    if (j == null) return null;
    try {
      return SwapSave(
        level: j['level'] as int,
        board: (j['board'] as List).cast<int>(),
        moves: j['moves'] as int,
        hintsUsed: j['hints'] as int,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Level progress for the Swap Puzzle mode: highest unlocked level, stars
/// per level and the unfinished level (if any).
class SwapRepository {
  SwapRepository(this._store);

  final LocalStore _store;
  static const _key = 'swap_progress_v1';
  static const hintsPerLevel = 3;

  Map<String, dynamic> get _data => _store.readMap(_key) ?? {};

  int get unlocked => (_data['unlocked'] as int?) ?? 1;

  int starsOf(int level) => ((_data['stars'] as Map?)?['$level'] as int?) ?? 0;

  int get totalStars => ((_data['stars'] as Map?)?.values.fold<int>(0, (a, b) => a + (b as int))) ?? 0;

  SwapSave? saveOf(int level) {
    final s = SwapSave.fromJson((_data['current'] as Map?)?.cast<String, dynamic>());
    return s != null && s.level == level ? s : null;
  }

  Future<void> writeSave(SwapSave s) {
    final d = _data;
    d['current'] = s.toJson();
    return _store.writeJson(_key, d);
  }

  Future<void> complete(int level, int stars) {
    final d = _data;
    final map = ((d['stars'] as Map?) ?? {}).cast<String, dynamic>();
    final old = (map['$level'] as int?) ?? 0;
    if (stars > old) map['$level'] = stars;
    d['stars'] = map;
    if (level + 1 > unlocked) d['unlocked'] = level + 1;
    d.remove('current');
    return _store.writeJson(_key, d);
  }

  /// Total number of levels: one per bundled picture.
  static int get levelCount => app.catalog.allBundledPictures.length;

  /// Picture of a level. Categories take turns so neighbouring levels look
  /// different (animal, fruit, vehicle, nature, city, art, animal...).
  static PictureInfo pictureFor(int level) {
    final cats = app.catalog.pictureCategories.where((c) => c.pictures.isNotEmpty).toList();
    final i = level - 1;
    final cat = cats[i % cats.length];
    return cat.pictures[(i ~/ cats.length) % cat.pictures.length];
  }
}
