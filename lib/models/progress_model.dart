import 'puzzle_model.dart';

/// A puzzle that has been started but not finished.
class SavedGame {
  SavedGame({
    required this.config,
    required this.elapsedMs,
    required this.moves,
    required this.hintsUsed,
    required this.previewsUsed,
    this.pieces = const [],
    this.trayOrder = const [],
    required this.placedCount,
    required this.updatedAt,
    this.board,
  });

  final PuzzleConfig config;
  final int elapsedMs;
  final int moves;
  final int hintsUsed;
  final int previewsUsed;

  /// Per piece id: [location, x, y, rotation].
  final List<List<dynamic>> pieces;
  final List<int> trayOrder;
  final int placedCount;
  final DateTime updatedAt;

  /// Swap puzzle: tile id in every grid cell (null for very old saves).
  final List<int>? board;

  String get id => config.saveId;
  int get total => config.difficulty.pieceCount;
  double get percent => total == 0 ? 0 : placedCount / total;

  Map<String, dynamic> toJson() => {
    'config': config.toJson(),
    'elapsedMs': elapsedMs,
    'moves': moves,
    'hintsUsed': hintsUsed,
    'previewsUsed': previewsUsed,
    'pieces': pieces,
    'trayOrder': trayOrder,
    'placedCount': placedCount,
    'updatedAt': updatedAt.millisecondsSinceEpoch,
    if (board != null) 'board': board,
  };

  factory SavedGame.fromJson(Map<String, dynamic> j) => SavedGame(
    config: PuzzleConfig.fromJson((j['config'] as Map).cast<String, dynamic>()),
    elapsedMs: j['elapsedMs'] as int,
    moves: j['moves'] as int,
    hintsUsed: j['hintsUsed'] as int,
    previewsUsed: j['previewsUsed'] as int? ?? 0,
    pieces: ((j['pieces'] as List?) ?? const []).map((e) => (e as List).toList()).toList(),
    trayOrder: ((j['trayOrder'] as List?) ?? const []).cast<int>(),
    placedCount: j['placedCount'] as int,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(j['updatedAt'] as int),
    board: (j['board'] as List?)?.cast<int>(),
  );
}

/// A finished puzzle, kept in My Puzzles and used for statistics/unlocks.
class CompletedRecord {
  CompletedRecord({
    required this.config,
    required this.timeMs,
    required this.moves,
    required this.hintsUsed,
    required this.previewsUsed,
    required this.stars,
    required this.completedAt,
  });

  final PuzzleConfig config;
  final int timeMs;
  final int moves;
  final int hintsUsed;
  final int previewsUsed;
  final int stars;
  final DateTime completedAt;

  Map<String, dynamic> toJson() => {
    'config': config.toJson(),
    'timeMs': timeMs,
    'moves': moves,
    'hintsUsed': hintsUsed,
    'previewsUsed': previewsUsed,
    'stars': stars,
    'completedAt': completedAt.millisecondsSinceEpoch,
  };

  factory CompletedRecord.fromJson(Map<String, dynamic> j) => CompletedRecord(
    config: PuzzleConfig.fromJson((j['config'] as Map).cast<String, dynamic>()),
    timeMs: j['timeMs'] as int,
    moves: j['moves'] as int,
    hintsUsed: j['hintsUsed'] as int,
    previewsUsed: j['previewsUsed'] as int? ?? 0,
    stars: j['stars'] as int,
    completedAt: DateTime.fromMillisecondsSinceEpoch(j['completedAt'] as int),
  );
}

class GameSettings {
  GameSettings({this.music = true, this.sound = true, this.vibration = true, this.outlines = true});

  bool music;
  bool sound;
  bool vibration;
  bool outlines;

  Map<String, dynamic> toJson() => {'music': music, 'sound': sound, 'vibration': vibration, 'outlines': outlines};

  factory GameSettings.fromJson(Map<String, dynamic> j) => GameSettings(
    music: j['music'] as bool? ?? true,
    sound: j['sound'] as bool? ?? true,
    vibration: j['vibration'] as bool? ?? true,
    outlines: j['outlines'] as bool? ?? true,
  );
}

/// Daily puzzle streak bookkeeping. Pure logic so it can be unit tested.
class DailyState {
  DailyState({this.streak = 0, this.best = 0, this.lastCompleted, List<String>? history}) : history = history ?? [];

  int streak;
  int best;

  /// yyyy-mm-dd of the last finished daily puzzle.
  String? lastCompleted;
  final List<String> history;

  bool isDone(String day) => history.contains(day);

  /// Streak to display today: a streak is alive if the last completion was
  /// today or yesterday.
  int currentStreak(DateTime today) {
    if (lastCompleted == null) return 0;
    final last = _parse(lastCompleted!);
    final diff = DateTime(today.year, today.month, today.day).difference(last).inDays;
    return diff <= 1 ? streak : 0;
  }

  void markCompleted(DateTime today) {
    final key = _key(today);
    if (history.contains(key)) return;
    if (lastCompleted != null) {
      final diff = DateTime(today.year, today.month, today.day).difference(_parse(lastCompleted!)).inDays;
      streak = diff == 1 ? streak + 1 : 1;
    } else {
      streak = 1;
    }
    if (streak > best) best = streak;
    lastCompleted = key;
    history.add(key);
  }

  static String _key(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static DateTime _parse(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  Map<String, dynamic> toJson() => {'streak': streak, 'best': best, 'lastCompleted': lastCompleted, 'history': history};

  factory DailyState.fromJson(Map<String, dynamic> j) => DailyState(
    streak: j['streak'] as int? ?? 0,
    best: j['best'] as int? ?? 0,
    lastCompleted: j['lastCompleted'] as String?,
    history: (j['history'] as List?)?.cast<String>().toList(),
  );
}
