/// Play-time clock that can be frozen (pause, app in background).
class PuzzleTimer {
  PuzzleTimer({int initialMs = 0}) : _accumulated = initialMs;

  int _accumulated;
  DateTime? _runningSince;

  bool get isRunning => _runningSince != null;

  int get elapsedMs =>
      _accumulated + (_runningSince == null ? 0 : DateTime.now().difference(_runningSince!).inMilliseconds);

  void start() => _runningSince ??= DateTime.now();

  void pause() {
    if (_runningSince == null) return;
    _accumulated = elapsedMs;
    _runningSince = null;
  }

  void reset() {
    _accumulated = 0;
    _runningSince = null;
  }
}
