import 'package:material_ui/material_ui.dart';

import '../../data/app_state.dart';
import '../../data/repositories/swap_repository.dart';
import '../../game_engine/controllers/puzzle_scoring_manager.dart';
import '../../game_engine/swap/swap_engine.dart';
import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/common/ui_kit.dart';
import '../result/result_screen.dart';

/// Current state of a swap game, for saving and scoring.
class SwapSnapshot {
  SwapSnapshot({
    required this.board,
    required this.moves,
    required this.hintsUsed,
    required this.previewsUsed,
    required this.elapsedMs,
  });

  final List<int> board;
  final int moves;
  final int hintsUsed;
  final int previewsUsed;
  final int elapsedMs;

  int get correct {
    var n = 0;
    for (var i = 0; i < board.length; i++) {
      if (board[i] == i) n++;
    }
    return n;
  }
}

/// Where a swap game comes from (a category picture + size, the daily
/// puzzle, or a numbered level) and what happens when it is saved or won.
abstract class SwapSession {
  PictureInfo get picture;
  int get cols;
  int get rows;
  int get hintsAllowed;
  double get maxZoom;
  String get title;
  String get subtitle;

  /// Timed mode: seconds for the countdown shown in the HUD.
  int? get countdownSeconds => null;

  int get seed;
  SwapSnapshot? get resume;

  void save(SwapSnapshot s);

  /// Called once the picture is complete. Return true to show the in-game
  /// "Well done" panel, false if the session navigated away itself.
  Future<bool> finish(BuildContext context, SwapSnapshot s);

  int stars(SwapSnapshot s);

  /// Picture id, for the coin history (Preview / Hint).
  String get puzzleId => picture.id;
}

/// A picture from a category (Free, Timed or Daily) at one of the four
/// sizes from the game plan. Uses the plan's rules for hints, zoom, stars.
class PuzzleSwapSession extends SwapSession {
  PuzzleSwapSession({required this.config, required this.picture, this.saved});

  final PuzzleConfig config;
  @override
  final PictureInfo picture;
  final SavedGame? saved;

  Difficulty get d => config.difficulty;

  @override
  int get cols => d.cols;
  @override
  int get rows => d.rows;
  @override
  int get hintsAllowed => d.hints;
  @override
  double get maxZoom => d.maxZoom;
  @override
  String get title => config.mode == GameMode.daily ? 'DAILY PUZZLE' : picture.title;
  @override
  String get subtitle => '${d.label} · ${d.pieceCount} tiles${config.mode == GameMode.timed ? ' · Timed' : ''}';
  @override
  int? get countdownSeconds => config.mode == GameMode.timed ? d.targetSeconds : null;
  @override
  int get seed => config.seed;

  @override
  SwapSnapshot? get resume {
    final s = saved;
    if (s == null || s.board == null || s.board!.length != cols * rows) return null;
    return SwapSnapshot(
      board: s.board!,
      moves: s.moves,
      hintsUsed: s.hintsUsed,
      previewsUsed: s.previewsUsed,
      elapsedMs: s.elapsedMs,
    );
  }

  @override
  void save(SwapSnapshot s) {
    app.progress.saveGame(
      SavedGame(
        config: config,
        elapsedMs: s.elapsedMs,
        moves: s.moves,
        hintsUsed: s.hintsUsed,
        previewsUsed: s.previewsUsed,
        placedCount: s.correct,
        updatedAt: DateTime.now(),
        board: s.board,
      ),
    );
  }

  @override
  int stars(SwapSnapshot s) => PuzzleScoringManager.stars(
    difficulty: d,
    timeMs: s.elapsedMs,
    hintsUsed: s.hintsUsed,
    previewsUsed: s.previewsUsed,
  );

  @override
  Future<bool> finish(BuildContext context, SwapSnapshot s) async {
    final record = CompletedRecord(
      config: config,
      timeMs: s.elapsedMs,
      moves: s.moves,
      hintsUsed: s.hintsUsed,
      previewsUsed: s.previewsUsed,
      stars: stars(s),
      completedAt: DateTime.now(),
    );
    final unlocked = await app.progress.addCompleted(record, picture);
    // Completing a puzzle never adds coins: the balance stays as it is.
    app.ads.markPuzzleCompleted(); // every 5th: full-screen ad before the next puzzle
    if (context.mounted) {
      Navigator.of(context)
          .pushReplacement(GameRoute(ResultScreen(record: record, picture: picture, unlocked: unlocked)));
    }
    return false;
  }
}

/// Numbered level of the level path (grids grow as you go).
class LevelSwapSession extends SwapSession {
  LevelSwapSession(this.level);

  final int level;

  @override
  late final PictureInfo picture = SwapRepository.pictureFor(level);
  @override
  int get cols => SwapLevels.gridFor(level).$1;
  @override
  int get rows => SwapLevels.gridFor(level).$2;
  @override
  int get hintsAllowed => SwapRepository.hintsPerLevel;
  @override
  double get maxZoom => 2.5;
  @override
  String get title => 'LEVEL $level';
  @override
  String get subtitle => picture.title;
  @override
  late final int seed = level * 7919 + DateTime.now().millisecondsSinceEpoch;

  bool get hasNext => level < SwapRepository.levelCount;

  @override
  SwapSnapshot? get resume {
    final s = app.swap.saveOf(level);
    if (s == null || s.board.length != cols * rows) return null;
    return SwapSnapshot(board: s.board, moves: s.moves, hintsUsed: s.hintsUsed, previewsUsed: 0, elapsedMs: 0);
  }

  @override
  void save(SwapSnapshot s) =>
      app.swap.writeSave(SwapSave(level: level, board: s.board, moves: s.moves, hintsUsed: s.hintsUsed));

  @override
  int stars(SwapSnapshot s) => SwapLevels.stars(moves: s.moves, tiles: cols * rows, hintsUsed: s.hintsUsed);

  @override
  Future<bool> finish(BuildContext context, SwapSnapshot s) async {
    final st = stars(s);
    await app.swap.complete(level, st);
    // Completing a level never adds coins: the balance stays as it is.
    app.ads.markPuzzleCompleted(); // every 5th: full-screen ad before the next level
    return true;
  }
}
