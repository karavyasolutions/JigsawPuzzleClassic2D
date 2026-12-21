/// A small, platform-independent deterministic random generator (xorshift32
/// with a splitmix-style seed scramble).
///
/// Dart's own [Random] is deterministic for a given seed but its algorithm is
/// not guaranteed across SDK versions. Saved puzzles store only a seed, so the
/// sequence must never change: this class owns the algorithm.
class SeededRandom {
  SeededRandom(int seed) : _state = _scramble(seed);

  static const int _mask = 0xFFFFFFFF;
  int _state;

  static int _scramble(int seed) {
    var z = (seed & _mask) ^ 0x9E3779B9;
    z = ((z ^ (z >> 16)) * 0x85EBCA6B) & _mask;
    z = ((z ^ (z >> 13)) * 0xC2B2AE35) & _mask;
    z = (z ^ (z >> 16)) & _mask;
    return z == 0 ? 0x1234567 : z;
  }

  int nextUint32() {
    var x = _state;
    x ^= (x << 13) & _mask;
    x ^= x >> 17;
    x ^= (x << 5) & _mask;
    _state = x & _mask;
    return _state;
  }

  /// Uniform double in [0, 1).
  double nextDouble() => nextUint32() / 4294967296.0;

  /// Uniform int in [0, max).
  int nextInt(int max) => (nextDouble() * max).floor().clamp(0, max - 1);

  double range(double min, double max) => min + (max - min) * nextDouble();

  bool nextBool() => nextUint32() & 1 == 1;

  /// Fisher–Yates shuffle in place.
  void shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final t = list[i];
      list[i] = list[j];
      list[j] = t;
    }
  }
}

/// Stable string hash (FNV-1a, 32-bit) used to derive seeds from ids/dates.
int stableHash(String s) {
  var h = 0x811C9DC5;
  for (final c in s.codeUnits) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h;
}

String formatDuration(int ms) {
  final total = ms ~/ 1000;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDateKey(String key) {
  final p = key.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String prettyDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';
