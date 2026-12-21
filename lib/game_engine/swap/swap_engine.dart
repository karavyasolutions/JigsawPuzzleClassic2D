import '../../core/utils/seeded_random.dart';

/// Swap puzzle rules (level mode):
/// * The picture is cut into a grid of tiles and every tile sits in some
///   grid cell, shuffled.
/// * Drag a tile onto another cell to swap them. Tiles that are correct
///   neighbours (next to each other exactly as in the picture) join into a
///   group and move together.
/// * When a group is dragged, the tiles under its new cells move into the
///   cells it left behind.
/// * Groups that sit in their correct place are locked.
/// * The level is won when every tile is in its own cell.
class SwapEngine {
  SwapEngine({required this.cols, required this.rows, required List<int> board})
    : board = List<int>.of(board),
      assert(board.length == cols * rows) {
    _regroup();
  }

  /// New shuffled level. No tile starts in its own cell and no two tiles
  /// start as correct neighbours (so the player makes every join).
  factory SwapEngine.shuffled({required int cols, required int rows, required int seed}) {
    final n = cols * rows;
    final rnd = SeededRandom(seed);
    final list = List<int>.generate(n, (i) => i);
    for (var attempt = 0; attempt < 400; attempt++) {
      rnd.shuffle(list);
      final e = SwapEngine(cols: cols, rows: rows, board: list);
      final fixedOk = List.generate(n, (i) => list[i] != i).every((b) => b);
      if (fixedOk && e.groupCount == n) return e;
    }
    // Fallback for tiny grids: a cyclic shift is always a derangement.
    final shifted = List<int>.generate(n, (i) => (i + 1) % n);
    return SwapEngine(cols: cols, rows: rows, board: shifted);
  }

  final int cols;
  final int rows;

  /// board[cell] = tile id. Tile id t belongs in cell t.
  final List<int> board;

  /// Group id of every cell (cells of one group share an id).
  late List<int> groupOfCell;
  int moves = 0;

  int get count => cols * rows;
  int get groupCount => groupOfCell.toSet().length;
  bool get solved {
    for (var i = 0; i < board.length; i++) {
      if (board[i] != i) return false;
    }
    return true;
  }

  int correctCount() {
    var n = 0;
    for (var i = 0; i < board.length; i++) {
      if (board[i] == i) n++;
    }
    return n;
  }

  int cellOf(int col, int row) => row * cols + col;
  int colOf(int cell) => cell % cols;
  int rowOf(int cell) => cell ~/ cols;

  /// True when the tiles in [a] and the cell to its right / below are
  /// neighbours in the picture too.
  bool joinedRight(int cell) {
    final c = colOf(cell);
    if (c + 1 >= cols) return false;
    final t = board[cell], u = board[cell + 1];
    return u == t + 1 && t % cols != cols - 1;
  }

  bool joinedDown(int cell) {
    final r = rowOf(cell);
    if (r + 1 >= rows) return false;
    final t = board[cell], u = board[cell + cols];
    return u == t + cols;
  }

  List<int> cellsOfGroup(int cell) {
    final g = groupOfCell[cell];
    return [
      for (var i = 0; i < count; i++)
        if (groupOfCell[i] == g) i,
    ];
  }

  /// A group is locked when all its tiles are in their own cells.
  bool isLocked(int cell) => cellsOfGroup(cell).every((c) => board[c] == c);

  void _regroup() {
    final parent = List<int>.generate(count, (i) => i);
    int find(int x) {
      while (parent[x] != x) {
        parent[x] = parent[parent[x]];
        x = parent[x];
      }
      return x;
    }

    void union(int a, int b) {
      final ra = find(a), rb = find(b);
      if (ra != rb) parent[ra] = rb;
    }

    for (var i = 0; i < count; i++) {
      if (joinedRight(i)) union(i, i + 1);
      if (joinedDown(i)) union(i, i + cols);
    }
    groupOfCell = [for (var i = 0; i < count; i++) find(i)];
  }

  /// Checks whether the group at [fromCell] can be dropped with its grabbed
  /// cell on [toCell]. Returns the target cells, or null if it would stick
  /// out of the board or the move does nothing.
  List<int>? targetCells(int fromCell, int toCell) {
    if (isLocked(fromCell)) return null;
    final dc = colOf(toCell) - colOf(fromCell);
    final dr = rowOf(toCell) - rowOf(fromCell);
    if (dc == 0 && dr == 0) return null;
    final out = <int>[];
    for (final c in cellsOfGroup(fromCell)) {
      final nc = colOf(c) + dc, nr = rowOf(c) + dr;
      if (nc < 0 || nr < 0 || nc >= cols || nr >= rows) return null;
      final t = cellOf(nc, nr);
      // Cannot push a locked tile out of its place.
      if (board[t] == t && isLocked(t) && !cellsOfGroup(fromCell).contains(t)) return null;
      out.add(t);
    }
    return out;
  }

  /// Moves the group grabbed at [fromCell] so that cell lands on [toCell].
  /// Displaced tiles fill the cells the group left. Returns a map
  /// tile id -> old cell for every tile that moved (for animation), or null
  /// if the move is not allowed.
  Map<int, int>? move(int fromCell, int toCell) {
    final targets = targetCells(fromCell, toCell);
    if (targets == null) return null;
    final source = cellsOfGroup(fromCell);
    final dc = colOf(toCell) - colOf(fromCell);
    final dr = rowOf(toCell) - rowOf(fromCell);
    final sourceSet = source.toSet();
    final targetSet = targets.toSet();
    final vacated = source.where((c) => !targetSet.contains(c)).toList();
    final displaced = targets.where((c) => !sourceSet.contains(c)).toList();

    // Pair each displaced cell with the vacated cell "behind" it: shift it
    // back against the move direction until it lands on a vacated cell.
    // This keeps blocks of displaced tiles together where possible.
    final assign = <int, int>{};
    final freeVacated = vacated.toSet();
    for (final d in displaced) {
      var c = colOf(d), r = rowOf(d);
      int? found;
      for (var k = 0; k < cols + rows; k++) {
        c -= dc;
        r -= dr;
        if (c < 0 || r < 0 || c >= cols || r >= rows) break;
        final cell = cellOf(c, r);
        if (freeVacated.contains(cell)) {
          found = cell;
          break;
        }
      }
      if (found != null) {
        assign[d] = found;
        freeVacated.remove(found);
      }
    }
    // Anything left over is paired in reading order.
    final restD = displaced.where((d) => !assign.containsKey(d)).toList()..sort();
    final restV = freeVacated.toList()..sort();
    for (var i = 0; i < restD.length; i++) {
      assign[restD[i]] = restV[i];
    }

    final old = List<int>.of(board);
    final moved = <int, int>{};
    for (final s in source) {
      final t = cellOf(colOf(s) + dc, rowOf(s) + dr);
      board[t] = old[s];
      moved[old[s]] = s;
    }
    assign.forEach((d, v) {
      board[v] = old[d];
      moved[old[d]] = d;
    });
    moves++;
    _regroup();
    return moved;
  }

  /// Hint: puts one wrong tile into its own cell (a plain swap, ignoring
  /// groups). Returns the moved tiles like [move], or null when solved.
  Map<int, int>? hint() {
    for (var cell = 0; cell < count; cell++) {
      if (board[cell] == cell) continue;
      // Prefer tiles that are not part of a bigger group.
      if (cellsOfGroup(cell).length > 1) continue;
      final from = board.indexOf(cell);
      if (cellsOfGroup(from).length > 1) continue;
      return _swap(from, cell);
    }
    for (var cell = 0; cell < count; cell++) {
      if (board[cell] != cell) return _swap(board.indexOf(cell), cell);
    }
    return null;
  }

  Map<int, int> _swap(int a, int b) {
    final ta = board[a], tb = board[b];
    board[a] = tb;
    board[b] = ta;
    _regroup();
    return {ta: a, tb: b};
  }
}

/// Grid size for each level: starts small and grows.
class SwapLevels {
  SwapLevels._();

  static const List<(int, int)> _sizes = [(3, 3), (3, 4), (4, 4), (4, 5), (4, 6), (5, 6), (5, 7), (6, 8)];

  /// Levels per grid size before it grows.
  static const int perSize = 4;

  static (int cols, int rows) gridFor(int level) {
    final i = ((level - 1) ~/ perSize).clamp(0, _sizes.length - 1);
    return _sizes[i];
  }

  /// Stars from moves: 3 if close to the minimum, then 2, then 1.
  static int stars({required int moves, required int tiles, required int hintsUsed}) {
    var s = 3;
    if (moves > tiles) s--;
    if (moves > tiles * 1.6) s--;
    if (hintsUsed > 0) s--;
    return s.clamp(1, 3);
  }
}
