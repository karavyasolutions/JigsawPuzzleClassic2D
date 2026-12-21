import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/game_engine/controllers/puzzle_scoring_manager.dart';
import 'package:jigsaw_puzzle/game_engine/controllers/puzzle_timer.dart';
import 'package:jigsaw_puzzle/game_engine/swap/swap_engine.dart';
import 'package:jigsaw_puzzle/models/progress_model.dart';
import 'package:jigsaw_puzzle/models/puzzle_model.dart';

void main() {
  group('Difficulty (plan section 6)', () {
    test('tile counts: 12 / 24 / 48 / 64', () {
      expect(Difficulty.easy.pieceCount, 12);
      expect((Difficulty.easy.cols, Difficulty.easy.rows), (3, 4));
      expect(Difficulty.medium.pieceCount, 24);
      expect((Difficulty.medium.cols, Difficulty.medium.rows), (4, 6));
      expect(Difficulty.hard.pieceCount, 48);
      expect((Difficulty.hard.cols, Difficulty.hard.rows), (6, 8));
      expect(Difficulty.expert.pieceCount, 64);
      expect((Difficulty.expert.cols, Difficulty.expert.rows), (8, 8));
    });

    test('helps per level', () {
      expect(Difficulty.easy.hints, 5);
      expect(Difficulty.medium.hints, 3);
      expect(Difficulty.hard.hintsAllowed, isFalse, reason: 'Hard is preview only');
      expect(Difficulty.expert.hintsAllowed, isFalse);
      expect(Difficulty.expert.maxZoom, greaterThan(Difficulty.easy.maxZoom));
    });

    test('every size makes a playable shuffled swap board', () {
      for (final d in Difficulty.values) {
        final e = SwapEngine.shuffled(cols: d.cols, rows: d.rows, seed: 5);
        expect(e.count, d.pieceCount);
        expect(e.correctCount(), 0);
      }
    });
  });

  group('Scoring, timer, daily streak, saves', () {
    test('stars depend on time, hints and previews', () {
      const d = Difficulty.easy;
      expect(PuzzleScoringManager.stars(difficulty: d, timeMs: 60000, hintsUsed: 0, previewsUsed: 0), 3);
      expect(PuzzleScoringManager.stars(difficulty: d, timeMs: 60000, hintsUsed: 1, previewsUsed: 0), 2);
      expect(PuzzleScoringManager.stars(difficulty: d, timeMs: 999999, hintsUsed: 0, previewsUsed: 0), 2);
      expect(PuzzleScoringManager.stars(difficulty: d, timeMs: 999999, hintsUsed: 2, previewsUsed: 9), 1);
    });

    test('timer freezes while paused', () async {
      final t = PuzzleTimer(initialMs: 5000)..start();
      await Future<void>.delayed(const Duration(milliseconds: 60));
      t.pause();
      final frozen = t.elapsedMs;
      expect(frozen, greaterThanOrEqualTo(5050));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(t.elapsedMs, frozen);
    });

    test('daily streak counts consecutive days and resets after a gap', () {
      final s = DailyState();
      s.markCompleted(DateTime(2026, 12, 1));
      s.markCompleted(DateTime(2026, 12, 2));
      s.markCompleted(DateTime(2026, 12, 2)); // same day twice
      s.markCompleted(DateTime(2026, 12, 3));
      expect(s.streak, 3);
      expect(s.currentStreak(DateTime(2026, 12, 4)), 3, reason: 'still alive the next day');
      expect(s.currentStreak(DateTime(2026, 12, 6)), 0, reason: 'broken after a missed day');
      s.markCompleted(DateTime(2026, 12, 6));
      expect(s.streak, 1);
      expect(s.best, 3);
      expect(s.history.length, 4);
      final round = DailyState.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>);
      expect(round.best, 3);
      expect(round.isDone('2026-12-06'), isTrue);
    });

    test('a saved swap game survives JSON and restores the exact board', () {
      const config = PuzzleConfig(pictureId: 'animals_cat', difficulty: Difficulty.easy, seed: 77);
      final e = SwapEngine.shuffled(cols: 3, rows: 4, seed: 77);
      e.move(0, 5);
      final save = SavedGame(
        config: config,
        elapsedMs: 98765,
        moves: e.moves,
        hintsUsed: 1,
        previewsUsed: 2,
        placedCount: e.correctCount(),
        updatedAt: DateTime(2026, 12, 17, 10),
        board: e.board,
      );
      final back = SavedGame.fromJson(jsonDecode(jsonEncode(save.toJson())) as Map<String, dynamic>);
      expect(back.board, e.board);
      expect(back.moves, 1);
      expect(back.elapsedMs, 98765);
      expect(back.config.seed, 77);
      final again = SwapEngine(cols: 3, rows: 4, board: back.board!);
      expect(again.groupOfCell, e.groupOfCell);
    });

    test('old saves without a board still load', () {
      final j = {
        'config': const PuzzleConfig(pictureId: 'a_b', difficulty: Difficulty.medium, seed: 1).toJson(),
        'elapsedMs': 1,
        'moves': 0,
        'hintsUsed': 0,
        'pieces': [],
        'trayOrder': [],
        'placedCount': 0,
        'updatedAt': 0,
      };
      expect(SavedGame.fromJson(j).board, isNull);
    });
  });
}
