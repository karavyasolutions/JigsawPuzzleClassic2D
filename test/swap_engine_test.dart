import 'package:flutter_test/flutter_test.dart';
import 'package:jigsaw_puzzle/game_engine/swap/swap_engine.dart';

void main() {
  group('SwapEngine', () {
    test('a new level is shuffled: no tile in place, no starting groups', () {
      for (final (c, r) in [(3, 3), (4, 3), (6, 5), (8, 6)]) {
        for (var seed = 1; seed < 20; seed++) {
          final e = SwapEngine.shuffled(cols: c, rows: r, seed: seed);
          expect(e.board.toSet().length, c * r);
          expect(e.correctCount(), 0);
          expect(e.groupCount, c * r);
          expect(e.solved, isFalse);
        }
      }
    });

    test('same seed gives the same level', () {
      final a = SwapEngine.shuffled(cols: 5, rows: 4, seed: 42);
      final b = SwapEngine.shuffled(cols: 5, rows: 4, seed: 42);
      expect(a.board, b.board);
    });

    test('dragging one tile onto another swaps them', () {
      final e = SwapEngine(cols: 3, rows: 3, board: [8, 1, 2, 3, 4, 5, 6, 7, 0]);
      final moved = e.move(8, 0);
      expect(moved, isNotNull);
      expect(e.board, [0, 1, 2, 3, 4, 5, 6, 7, 8]);
      expect(e.solved, isTrue);
      expect(e.moves, 1);
    });

    test('correct neighbours join into a group, wrong neighbours do not', () {
      // Tiles 0 and 1 side by side (correct), 3 below 0 (correct).
      final e = SwapEngine(cols: 3, rows: 3, board: [0, 1, 5, 3, 8, 2, 6, 7, 4]);
      expect(e.groupOfCell[0], e.groupOfCell[1]);
      expect(e.groupOfCell[0], e.groupOfCell[3]);
      expect(e.groupOfCell[1] == e.groupOfCell[2], isFalse);
      // 2 at the end of a row and 3 at the start of the next are not neighbours.
      final f = SwapEngine(cols: 3, rows: 3, board: [4, 8, 2, 3, 0, 7, 1, 6, 5]);
      expect(f.groupOfCell[2] == f.groupOfCell[3], isFalse);
    });

    test('a group moves together and displaced tiles fill the gap', () {
      // Tiles 4,5 joined at cells 0,1. Move the group one row down.
      final e = SwapEngine(cols: 3, rows: 3, board: [4, 5, 0, 1, 2, 3, 6, 8, 7]);
      expect(e.cellsOfGroup(0).toSet(), {0, 1});
      final moved = e.move(0, 3);
      expect(moved, isNotNull);
      expect(e.board[3], 4);
      expect(e.board[4], 5);
      // The tiles that were at 3 and 4 moved up into 0 and 1.
      expect(e.board[0], 1);
      expect(e.board[1], 2);
      expect(e.board.toSet().length, 9);
    });

    test('a group cannot stick out of the board', () {
      final e = SwapEngine(cols: 3, rows: 3, board: [4, 5, 0, 1, 2, 3, 6, 8, 7]);
      // Grabbing tile 5 (cell 1) and dropping on cell 2 would push tile 4... fine,
      // but dropping on the right edge with the left part grabbed sticks out.
      expect(e.move(1, 2), isNotNull);
      final f = SwapEngine(cols: 3, rows: 3, board: [4, 5, 0, 1, 2, 3, 6, 8, 7]);
      expect(f.move(0, 2), isNull); // 4 on cell 2 -> 5 would be off the board
      expect(f.moves, 0);
    });

    test('groups in their own place are locked', () {
      final e = SwapEngine(cols: 3, rows: 3, board: [0, 1, 5, 3, 8, 2, 6, 7, 4]);
      expect(e.isLocked(0), isTrue);
      expect(e.move(0, 2), isNull);
      // Other tiles cannot push a locked tile away either.
      expect(e.move(2, 1), isNull);
      expect(e.move(2, 5), isNotNull);
    });

    test('board stays a permutation through many random moves', () {
      final e = SwapEngine.shuffled(cols: 6, rows: 5, seed: 9);
      var k = 7;
      for (var i = 0; i < 400; i++) {
        k = (k * 1103515245 + 12345) & 0x7FFFFFFF;
        e.move(k % 30, (k ~/ 30) % 30);
        expect(e.board.toSet().length, 30);
      }
    });

    test('hints always finish the puzzle', () {
      final e = SwapEngine.shuffled(cols: 5, rows: 4, seed: 3);
      var n = 0;
      while (!e.solved) {
        expect(e.hint(), isNotNull);
        n++;
        expect(n, lessThanOrEqualTo(20));
      }
      expect(e.hint(), isNull);
    });
  });

  group('SwapLevels', () {
    test('grid grows with the level', () {
      expect(SwapLevels.gridFor(1), (3, 3));
      expect(SwapLevels.gridFor(4), (3, 3));
      expect(SwapLevels.gridFor(5), (3, 4));
      expect(SwapLevels.gridFor(500), (6, 8));
    });

    test('stars', () {
      expect(SwapLevels.stars(moves: 9, tiles: 9, hintsUsed: 0), 3);
      expect(SwapLevels.stars(moves: 12, tiles: 9, hintsUsed: 0), 2);
      expect(SwapLevels.stars(moves: 30, tiles: 9, hintsUsed: 0), 1);
      expect(SwapLevels.stars(moves: 5, tiles: 9, hintsUsed: 2), 2);
    });
  });
}
