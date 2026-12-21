import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';

/// Difficulty levels exactly as defined in the game plan (section 6).
///
/// Every puzzle is played as a swap puzzle: the picture is cut into this
/// grid of tiles, shuffled, and tiles are swapped back into place.
///
/// | Level  | Tiles       | Helps                 |
/// | Easy   | 12 (3 x 4)  | 5 hints, preview      |
/// | Medium | 24 (4 x 6)  | 3 hints, preview      |
/// | Hard   | 48 (6 x 8)  | preview only          |
/// | Expert | 64 (8 x 8)  | preview, zoom         |
enum Difficulty {
  // The board is portrait (3:4) so it fills a phone screen; grids stand
  // upright: 12 / 24 / 48 / 64 tiles.
  easy(cols: 3, rows: 4, label: 'Easy', grid: '3 x 4'),
  medium(cols: 4, rows: 6, label: 'Medium', grid: '4 x 6'),
  hard(cols: 6, rows: 8, label: 'Hard', grid: '6 x 8'),
  expert(cols: 8, rows: 8, label: 'Expert', grid: '8 x 8');

  const Difficulty({required this.cols, required this.rows, required this.label, required this.grid});

  final int cols;
  final int rows;
  final String label;
  final String grid;

  int get pieceCount => cols * rows;

  /// Hints are part of the helps for Easy and Medium only.
  int get hints => switch (this) {
    Difficulty.easy => 5,
    Difficulty.medium => 3,
    Difficulty.hard => 0,
    Difficulty.expert => 0,
  };

  bool get hintsAllowed => hints > 0;

  /// Time target used for stars (and for the Timed mode countdown).
  int get targetSeconds => switch (this) {
    Difficulty.easy => 120,
    Difficulty.medium => 300,
    Difficulty.hard => 600,
    Difficulty.expert => 900,
  };

  double get maxZoom => switch (this) {
    Difficulty.easy => 2.0,
    Difficulty.medium => 2.5,
    Difficulty.hard => 3.0,
    Difficulty.expert => 3.5,
  };

  Color get color => switch (this) {
    Difficulty.easy => AppColors.green,
    Difficulty.medium => AppColors.blue,
    Difficulty.hard => AppColors.purple,
    Difficulty.expert => AppColors.red,
  };

  String get helpsText => switch (this) {
    Difficulty.easy => 'Big tiles · 5 hints',
    Difficulty.medium => '4 x 6 tiles · 3 hints',
    Difficulty.hard => '6 x 8 tiles · preview only',
    Difficulty.expert => '8 x 8 tiles · pinch to zoom',
  };

  static Difficulty byName(String? name) =>
      Difficulty.values.firstWhere((d) => d.name == name, orElse: () => Difficulty.medium);
}

/// Game mode (section 5 of the plan). My Puzzles is a screen that resumes or
/// replays puzzles started in any of these modes.
enum GameMode { free, daily, timed }

/// Everything needed to start (or deterministically rebuild) one puzzle.
class PuzzleConfig {
  const PuzzleConfig({
    required this.pictureId,
    required this.difficulty,
    required this.seed,
    this.mode = GameMode.free,
    this.rotation = false,
    this.dailyDate,
  });

  final String pictureId;
  final Difficulty difficulty;
  final int seed;
  final GameMode mode;
  final bool rotation;
  final String? dailyDate;

  /// Save slot id. One in-progress save per picture+size (or per daily date).
  String get saveId => mode == GameMode.daily
      ? 'daily_$dailyDate'
      : '${pictureId}_${difficulty.name}${mode == GameMode.timed ? '_timed' : ''}';

  Map<String, dynamic> toJson() => {
    'pictureId': pictureId,
    'difficulty': difficulty.name,
    'seed': seed,
    'mode': mode.name,
    'rotation': rotation,
    'dailyDate': dailyDate,
  };

  factory PuzzleConfig.fromJson(Map<String, dynamic> j) => PuzzleConfig(
    pictureId: j['pictureId'] as String,
    difficulty: Difficulty.byName(j['difficulty'] as String?),
    seed: j['seed'] as int,
    mode: GameMode.values.firstWhere((m) => m.name == j['mode'], orElse: () => GameMode.free),
    rotation: j['rotation'] as bool? ?? false,
    dailyDate: j['dailyDate'] as String?,
  );
}
