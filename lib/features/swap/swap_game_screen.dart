import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/seeded_random.dart';
import '../../data/app_state.dart';
import '../../data/repositories/coin_manager.dart';
import '../../game_engine/controllers/puzzle_timer.dart';
import '../../game_engine/services/audio_service.dart';
import '../../game_engine/services/puzzle_image_loader.dart';
import '../../game_engine/swap/swap_engine.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/ads/ad_flows.dart';
import '../../widgets/ads/banner_ad_slot.dart';
import '../../widgets/buttons/button_3d.dart';
import '../../widgets/common/game_background.dart' show GameBackground, miniPiecePath;
import '../../widgets/common/ui_kit.dart';
import 'swap_session.dart';

/// The puzzle screen for every mode. The picture is cut into tiles and
/// shuffled; drag a tile (or a joined group) onto another spot to swap.
/// Correct neighbours join together; finish the picture to win.
class SwapGameScreen extends StatefulWidget {
  const SwapGameScreen({super.key, required this.session});

  final SwapSession session;

  @override
  State<SwapGameScreen> createState() => _SwapGameScreenState();
}

class _TileAnim {
  _TileAnim(this.from);
  final Offset from; // in cell units (col,row)
  double t = 0;
}

class _Spark {
  _Spark(this.pos, this.angle, this.speed, this.color);
  final Offset pos; // cell units
  final double angle, speed;
  final Color color;
  double t = 0;
}

class _SwapGameScreenState extends State<SwapGameScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  SwapSession get session => widget.session;
  late SwapEngine engine;
  late PuzzleTimer timer;
  ui.Image? image;
  int hintsUsed = 0;
  int previewsUsed = 0;
  bool won = false;
  bool showWin = false;
  bool paused = false;
  bool preview = false;
  double shine = -1;

  // Geometry: [base] is the board area at zoom 1; [board] is the zoomed and
  // panned picture rectangle (equal to base when not zoomed).
  Rect base = Rect.zero;
  double zoom = 1;
  Offset pan = Offset.zero;
  Rect get board => Rect.fromLTWH(base.left + pan.dx, base.top + pan.dy, base.width * zoom, base.height * zoom);
  double get cw => board.width / engine.cols;
  double get ch => board.height / engine.rows;

  // Gestures.
  final Map<int, Offset> pointers = {};
  bool pinching = false;
  bool gestureSpent = false; // after a pinch, ignore fingers until all lift
  double _pinchZoom0 = 1, _pinchDist0 = 1;
  Offset _pinchFrac = Offset.zero;
  int? grabCell;
  int? grabPointer;
  Offset grabOffset = Offset.zero; // finger - grabbed cell's top-left
  Offset downPos = Offset.zero;
  Offset finger = Offset.zero;
  bool dragging = false;
  int? selectedCell;
  double shake = 0;
  int? shakeCell;

  final Map<int, _TileAnim> anims = {};
  final List<_Spark> sparks = [];
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double time = 0;
  int _lastSecond = -1;
  final _repaint = ValueNotifier<int>(0);
  final _seconds = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final r = session.resume;
    if (r != null) {
      engine = SwapEngine(cols: session.cols, rows: session.rows, board: r.board)..moves = r.moves;
      hintsUsed = r.hintsUsed;
      previewsUsed = r.previewsUsed;
      timer = PuzzleTimer(initialMs: r.elapsedMs);
    } else {
      engine = SwapEngine.shuffled(cols: session.cols, rows: session.rows, seed: session.seed);
      timer = PuzzleTimer();
    }
    _ticker = createTicker(_tick)..start();
    PuzzleImageLoader.full(session.picture).then((img) {
      if (!mounted) return;
      setState(() => image = img);
      _startDeal();
      _save(); // shows up in Continue / My Puzzles straight away
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      app.audio.setAppActive(true);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      app.audio.setAppActive(false);
      // A rewarded video (or a coin popup) already froze the timer;
      // don't cover the board with the pause screen for it.
      if (!won && image != null && !paused && !_coinFlow && !app.ads.fullscreenShowing) _pause();
      _save();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (!won && image != null) {
      timer.pause();
      _save();
    }
    _ticker.dispose();
    _repaint.dispose();
    _seconds.dispose();
    super.dispose();
  }

  SwapSnapshot get snapshot => SwapSnapshot(
    board: List.of(engine.board),
    moves: engine.moves,
    hintsUsed: hintsUsed,
    previewsUsed: previewsUsed,
    elapsedMs: timer.elapsedMs,
  );

  void _save() {
    if (won || image == null) return;
    session.save(snapshot);
  }

  // ---- card deal at the start ----------------------------------------
  // Tiles arrive face down one by one like dealt cards, then flip over.
  bool dealing = false;
  double dealT = 0; // seconds since the deal started
  int _dealtSounds = 0;
  late List<double> dealSpin; // starting tilt of every card

  /// Delay between two cards (the whole deal stays under ~2 s).
  double get dealGap => math.min(0.085, 1.7 / engine.count);
  static const double dealFly = 0.32; // flight time of one card
  static const double flipTime = 0.34; // time for one card to turn over
  double get flipStart => (engine.count - 1) * dealGap + dealFly + 0.12;

  /// Flip wave: cards turn over in a diagonal sweep.
  double flipDelay(int cell) => math.min(0.5, (engine.colOf(cell) + engine.rowOf(cell)) * 0.035);
  double get dealEnd => flipStart + flipDelay(engine.count - 1) + flipTime;

  void _startDeal() {
    final r = math.Random();
    dealSpin = List.generate(engine.count, (_) => (r.nextDouble() - 0.5) * 0.9);
    dealing = true;
    dealT = -0.45; // let the screen finish fading in first
    _dealtSounds = 0;
    selectedCell = null;
  }

  void _tickDeal(double dt) {
    dealT += dt;
    // A soft "card" sound as cards land (thinned out for big grids).
    final landed = ((dealT - dealFly) / dealGap).floor() + 1;
    final every = engine.count <= 48 ? 1 : (engine.count / 30).ceil();
    while (_dealtSounds < math.min(landed, engine.count)) {
      if (_dealtSounds % every == 0) app.audio.play(Sfx.tap, volume: 0.35);
      _dealtSounds++;
    }
    if (dealT >= dealEnd) {
      dealing = false;
      app.audio.snap();
      if (!paused) timer.start();
      setState(() {});
    }
  }

  void _tick(Duration now) {
    final dt = _last == Duration.zero ? 0.016 : ((now - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = now;
    time += dt;
    if (dealing && !paused) _tickDeal(dt);
    final busy =
        dealing || anims.isNotEmpty || sparks.isNotEmpty || shake > 0 || shine >= 0 || dragging || selectedCell != null;
    anims.removeWhere((_, a) => (a.t += dt / 0.22) >= 1);
    sparks.removeWhere((s) => (s.t += dt / 0.7) >= 1);
    if (shake > 0) shake = math.max(0, shake - dt * 3);
    if (shine >= 0) {
      shine += dt / 1.1;
      if (shine > 1) shine = -1;
    }
    // Auto-scroll when dragging near the edge of a zoomed board.
    if (dragging && zoom > 1.01) {
      const edge = 44.0, speed = 520.0;
      var d = Offset.zero;
      if (finger.dx < base.left + edge) d += Offset(speed * dt, 0);
      if (finger.dx > base.right - edge) d -= Offset(speed * dt, 0);
      if (finger.dy < base.top + edge) d += Offset(0, speed * dt);
      if (finger.dy > base.bottom - edge) d -= Offset(0, speed * dt);
      if (d != Offset.zero) {
        pan += d;
        _clampPan();
      }
    }
    final sec = timer.elapsedMs ~/ 1000;
    if (sec != _lastSecond) {
      _lastSecond = sec;
      _seconds.value = sec;
    }
    if (busy) _repaint.value++;
  }

  void _dirty() => _repaint.value++;

  int? _cellAt(Offset p) {
    if (!base.inflate(2).contains(p) || !board.contains(p)) return null;
    final c = ((p.dx - board.left) / cw).floor().clamp(0, engine.cols - 1);
    final r = ((p.dy - board.top) / ch).floor().clamp(0, engine.rows - 1);
    return engine.cellOf(c, r);
  }

  Offset _cellPos(int cell) => Offset(board.left + engine.colOf(cell) * cw, board.top + engine.rowOf(cell) * ch);
  Offset _toCellUnits(Offset screen) => Offset((screen.dx - board.left) / cw, (screen.dy - board.top) / ch);

  void _deny(int cell) {
    shake = 1;
    shakeCell = cell;
    app.audio.denied();
  }

  void _clampPan() {
    final w = base.width * zoom, h = base.height * zoom;
    pan = Offset(pan.dx.clamp(base.width - w, 0.0), pan.dy.clamp(base.height - h, 0.0));
  }

  void _fit() {
    zoom = 1;
    pan = Offset.zero;
    setState(() {});
    _dirty();
  }

  // ---- gestures --------------------------------------------------------
  bool get _interactive => !won && !paused && !dealing && image != null;

  void _down(PointerDownEvent e) {
    pointers[e.pointer] = e.localPosition;
    if (!_interactive) return;
    if (pointers.length == 2 && session.maxZoom > 1) {
      // Second finger: start pinch-zoom, drop any drag.
      if (dragging && grabCell != null) _animateBack(grabCell!);
      grabCell = null;
      dragging = false;
      pinching = true;
      gestureSpent = true;
      final pts = pointers.values.toList();
      _pinchZoom0 = zoom;
      _pinchDist0 = math.max(1, (pts[0] - pts[1]).distance);
      final focal = (pts[0] + pts[1]) / 2;
      final b = board;
      _pinchFrac = Offset((focal.dx - b.left) / b.width, (focal.dy - b.top) / b.height);
      return;
    }
    if (pointers.length > 1 || gestureSpent) return;
    final cell = _cellAt(e.localPosition);
    if (cell == null) return;
    grabCell = cell;
    grabPointer = e.pointer;
    downPos = e.localPosition;
    finger = e.localPosition;
    grabOffset = e.localPosition - _cellPos(cell);
    dragging = false;
  }

  void _move(PointerMoveEvent e) {
    pointers[e.pointer] = e.localPosition;
    if (pinching && pointers.length >= 2) {
      final pts = pointers.values.take(2).toList();
      final dist = math.max(1.0, (pts[0] - pts[1]).distance);
      final focal = (pts[0] + pts[1]) / 2;
      final wasZoomed = zoom > 1.01;
      zoom = (_pinchZoom0 * dist / _pinchDist0).clamp(1.0, session.maxZoom);
      final w = base.width * zoom, h = base.height * zoom;
      final topLeft = focal - Offset(_pinchFrac.dx * w, _pinchFrac.dy * h);
      pan = topLeft - base.topLeft;
      _clampPan();
      _dirty();
      if (wasZoomed != zoom > 1.01) setState(() {});
      return;
    }
    if (grabCell == null || e.pointer != grabPointer) return;
    finger = e.localPosition;
    if (!dragging && (finger - downPos).distance > 9) {
      if (engine.isLocked(grabCell!)) {
        _deny(grabCell!);
        grabCell = null;
        return;
      }
      dragging = true;
      selectedCell = null;
      app.audio.pickup();
    }
    if (dragging) _dirty();
  }

  void _up(PointerEvent e) {
    pointers.remove(e.pointer);
    if (pinching) {
      if (pointers.length < 2) {
        pinching = false;
        setState(() {}); // FIT button
      }
      if (pointers.isEmpty) gestureSpent = false;
      return;
    }
    if (pointers.isEmpty) gestureSpent = false;
    if (e.pointer != grabPointer) return;
    final from = grabCell;
    grabCell = null;
    grabPointer = null;
    if (from == null || !_interactive) {
      dragging = false;
      return;
    }
    if (!dragging) {
      if (e is PointerUpEvent) _tap(from);
      return;
    }
    dragging = false;
    final target = _cellAt(finger - grabOffset + Offset(cw / 2, ch / 2));
    if (e is! PointerUpEvent || target == null || target == from) {
      _animateBack(from);
      return;
    }
    _doMove(from, target, fromDrag: true);
  }

  void _tap(int cell) {
    if (selectedCell == null) {
      if (engine.isLocked(cell)) {
        _deny(cell);
        return;
      }
      selectedCell = cell;
      app.audio.tap();
      _dirty();
      return;
    }
    final from = selectedCell!;
    selectedCell = null;
    _dirty();
    if (engine.cellsOfGroup(from).contains(cell)) return; // tap again = unselect
    _doMove(from, cell, fromDrag: false);
  }

  /// Where the dragged copy of [cell] is drawn (top-left, screen).
  Offset _dragPos(int cell, int grab) =>
      finger -
      grabOffset +
      Offset((engine.colOf(cell) - engine.colOf(grab)) * cw, (engine.rowOf(cell) - engine.rowOf(grab)) * ch);

  void _animateBack(int from) {
    for (final c in engine.cellsOfGroup(from)) {
      anims[engine.board[c]] = _TileAnim(_toCellUnits(_dragPos(c, from)));
    }
    app.audio.drop();
    _dirty();
  }

  void _doMove(int from, int to, {required bool fromDrag}) {
    final groupCellsBefore = engine.cellsOfGroup(from);
    final dragStarts = {for (final c in groupCellsBefore) c: _toCellUnits(_dragPos(c, from))};
    final groupsBefore = engine.groupCount;
    final moved = engine.move(from, to);
    if (moved == null) {
      if (fromDrag) _animateBack(from);
      _deny(from);
      return;
    }
    moved.forEach((tile, oldCell) {
      var start = Offset(engine.colOf(oldCell).toDouble(), engine.rowOf(oldCell).toDouble());
      if (fromDrag && dragStarts.containsKey(oldCell)) start = dragStarts[oldCell]!;
      anims[tile] = _TileAnim(start);
    });
    if (engine.groupCount < groupsBefore) {
      app.audio.snap();
      _burst(moved.keys);
    } else {
      app.audio.drop();
    }
    _afterChange();
  }

  void _afterChange() {
    if (engine.solved) {
      _win();
    } else {
      _save();
    }
    setState(() {});
    _dirty();
  }

  void _burst(Iterable<int> tiles) {
    final r = math.Random();
    var budget = 40;
    for (final t in tiles) {
      final cell = engine.board.indexOf(t);
      if (engine.cellsOfGroup(cell).length < 2) continue;
      final center = Offset(engine.colOf(cell) + 0.5, engine.rowOf(cell) + 0.5);
      for (var i = 0; i < 5 && budget > 0; i++, budget--) {
        sparks.add(
          _Spark(
            center,
            r.nextDouble() * math.pi * 2,
            0.4 + r.nextDouble() * 0.5,
            AppColors.pieceColors[r.nextInt(AppColors.pieceColors.length)],
          ),
        );
      }
    }
  }

  /// True while a coin popup (not enough coins / its video) is open, so
  /// extra taps can never start a second paid action.
  bool _coinFlow = false;

  /// When the last hint was given: taps closer than this are ignored, so a
  /// double tap never buys two hints by accident.
  DateTime _lastHint = DateTime(0);

  /// Hint button: "Need a Hint?" popup first. Pays [CoinManager.hintCost]
  /// coins (or a watched ad) only after the player confirms.
  Future<void> _useHint() async {
    if (!_interactive || _coinFlow) return;
    if (DateTime.now().difference(_lastHint) < const Duration(milliseconds: 600)) return;
    if (engine.correctCount() == engine.count) return; // nothing to fix
    final ok = await _askPaidHelp(
      feature: 'Hint',
      cost: CoinManager.hintCost,
      title: 'Need a Hint?',
      question: 'Use ${CoinManager.hintCost} coins for a hint?',
      icon: Icons.lightbulb_rounded,
      color: const Color(0xFFF2A81D),
      pay: () => app.coins.useHint(puzzleId: session.puzzleId),
    );
    if (!ok || !mounted || won) return;
    final before = engine.groupCount;
    final moved = engine.hint();
    if (moved == null) return;
    _lastHint = DateTime.now();
    hintsUsed++;
    moved.forEach(
      (tile, oldCell) =>
          anims[tile] = _TileAnim(Offset(engine.colOf(oldCell).toDouble(), engine.rowOf(oldCell).toDouble())),
    );
    if (engine.groupCount < before) _burst(moved.keys);
    app.audio.snap();
    _afterChange();
  }

  /// Preview button: "See the Picture?" popup first. Pays
  /// [CoinManager.previewCost] coins (or a watched ad) only after the player
  /// confirms, then shows the full picture.
  Future<void> _openPreview() async {
    if (!_interactive || _coinFlow || preview) return;
    final ok = await _askPaidHelp(
      feature: 'Preview',
      cost: CoinManager.previewCost,
      title: 'See the Picture?',
      question: 'Use ${CoinManager.previewCost} coins to see the full picture?',
      icon: Icons.visibility_rounded,
      color: AppColors.purple,
      pay: () => app.coins.usePreview(puzzleId: session.puzzleId),
    );
    if (!ok || !mounted || won) return;
    previewsUsed++;
    _save();
    _showPreview();
  }

  /// Shared flow for Preview and Hint. Too few coins: the "Not enough coins"
  /// popup (with watch ad & earn). Otherwise the confirmation popup: YES pays
  /// once, WATCH AD INSTEAD is free after a whole video, NO changes nothing.
  /// The timer is frozen meanwhile. Returns true if the help was paid for.
  Future<bool> _askPaidHelp({
    required String feature,
    required int cost,
    required String title,
    required String question,
    required IconData icon,
    required Color color,
    required bool Function() pay,
  }) async {
    _coinFlow = true;
    timer.pause();
    try {
      app.audio.tap();
      if (!app.coins.hasEnough(cost)) {
        await AdFlows.notEnoughCoins(context, feature: feature, cost: cost);
        return false;
      }
      final choice = await showPaidHelpDialog(
        context,
        title: title,
        question: question,
        icon: icon,
        color: color,
        cost: cost,
      );
      if (!mounted) return false;
      if (choice == PaidHelpChoice.useCoins) {
        if (pay()) return true;
        await AdFlows.notEnoughCoins(context, feature: feature, cost: cost);
        return false;
      }
      if (choice == PaidHelpChoice.watchAd) return await AdFlows.watchInsteadOfCoins(context);
      return false; // NO: nothing paid, nothing shown
    } finally {
      _coinFlow = false;
      if (mounted && !paused && !won && !dealing) timer.start();
    }
  }

  void _showPreview() {
    app.audio.tap();
    setState(() => preview = true);
  }

  void _win() {
    won = true;
    selectedCell = null;
    shine = 0;
    timer.pause();
    final snap = snapshot;
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) app.audio.complete();
    });
    Future.delayed(const Duration(milliseconds: 1500), () async {
      if (!mounted) return;
      final show = await session.finish(context, snap);
      if (mounted && show) setState(() => showWin = true);
    });
  }

  void _pause() {
    if (won) return;
    timer.pause();
    _save();
    setState(() {
      paused = true;
      preview = false;
    });
  }

  void _resume() {
    if (!dealing) timer.start();
    setState(() => paused = false);
  }

  void _restart() {
    setState(() {
      engine = SwapEngine.shuffled(cols: engine.cols, rows: engine.rows, seed: DateTime.now().millisecondsSinceEpoch);
      hintsUsed = 0;
      previewsUsed = 0;
      timer = PuzzleTimer();
      won = false;
      showWin = false;
      paused = false;
      anims.clear();
      selectedCell = null;
      zoom = 1;
      pan = Offset.zero;
    });
    _startDeal();
    _save();
    _dirty();
  }

  bool _leaving = false;

  /// NEXT LEVEL / PLAY AGAIN after a win. An interstitial may show first
  /// (once every 5 completed games, handled by AppRoutes.playLevel).
  void _playLevel(int level) {
    if (_leaving) return;
    _leaving = true;
    AppRoutes.playLevel(context, level, replace: true).whenComplete(() => _leaving = false);
  }

  void _nextLevel() {
    final s = session;
    if (s is LevelSwapSession && s.hasNext) {
      _playLevel(s.level + 1);
    } else {
      Navigator.of(context).pop();
    }
  }

  // ---- UI --------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: paused || won || image == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (preview) {
            setState(() => preview = false);
          } else {
            _pause();
          }
        }
      },
      child: Scaffold(
        body: GameBackground(
          animate: false,
          bright: true,
          // The banner is outside the Stack: overlays must not cover an ad.
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          _topBar(),
                          _tools(),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
                              child: image == null
                                  ? Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const CircularProgressIndicator(color: Colors.white),
                                          const SizedBox(height: 14),
                                          Text('Cutting ${engine.count} tiles...', style: AppText.display(20)),
                                        ],
                                      ),
                                    )
                                  : LayoutBuilder(
                                      builder: (context, box) {
                                        final size = box.biggest;
                                        const frame = 18.0;
                                        const aspect = puzzleAspect;
                                        var w = size.width - frame * 2;
                                        var h = w / aspect;
                                        if (h > size.height - frame * 2) {
                                          h = size.height - frame * 2;
                                          w = h * aspect;
                                        }
                                        final nb = Rect.fromCenter(
                                          center: size.center(Offset.zero),
                                          width: w,
                                          height: h,
                                        );
                                        if (nb != base) {
                                          base = nb;
                                          _clampPan();
                                        }
                                        return Listener(
                                          behavior: HitTestBehavior.opaque,
                                          onPointerDown: _down,
                                          onPointerMove: _move,
                                          onPointerUp: _up,
                                          onPointerCancel: _up,
                                          child: RepaintBoundary(
                                            child: CustomPaint(size: size, painter: _SwapPainter(this)),
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ),
                        ],
                      ),
                      if (preview) _previewOverlay(),
                      if (paused) _pauseOverlay(),
                      if (showWin) _winOverlay(),
                    ],
                  ),
                ),
                const BannerAdSlot(compact: true),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
      child: Row(
        children: [
          RoundButton3D(
            icon: Icons.pause_rounded,
            color: AppColors.indigoLight,
            size: 46,
            onTap: image == null ? () => Navigator.of(context).pop() : _pause,
            tooltip: 'Pause',
          ),
          Expanded(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: FittedBox(fit: BoxFit.scaleDown, child: OutlinedTitle(session.title.toUpperCase(), size: 24)),
                ),
                Text(
                  session.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body(13, weight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _seconds,
            builder: (context, s, _) {
              final cd = session.countdownSeconds;
              final left = cd == null ? s : cd - s;
              final over = cd != null && left < 0;
              final text = cd == null
                  ? formatDuration(s * 1000)
                  : (over ? '+${formatDuration(-left * 1000)}' : formatDuration(left * 1000));
              return _Counter(
                icon: cd == null ? Icons.schedule_rounded : Icons.timer_rounded,
                label: 'TIME',
                value: text,
                color: over ? AppColors.red : AppColors.yellow,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tools() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 2),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  ListenableBuilder(
                    listenable: app.coins,
                    builder: (context, _) => _Counter(
                      leading: const GoldCoin(size: 24),
                      label: 'COINS',
                      value: '${app.coins.balance}',
                      color: const Color(0xFFFFC107),
                    ),
                  ),
                  const SizedBox(width: 6),
                  _Counter(icon: Icons.swap_horiz_rounded, label: 'MOVES', value: '${engine.moves}'),
                  const SizedBox(width: 6),
                  _Counter(
                    icon: Icons.check_circle_rounded,
                    label: 'DONE',
                    value: '${(engine.correctCount() * 100 / engine.count).floor()}%',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (zoom > 1.01) ...[
            Button3D(
              label: '',
              icon: Icons.zoom_out_map_rounded,
              color: AppColors.green,
              height: 46,
              width: 50,
              onTap: _fit,
            ),
            const SizedBox(width: 6),
          ],
          Button3D(
            label: '${CoinManager.previewCost}',
            icon: Icons.visibility_rounded,
            color: AppColors.purple,
            height: 46,
            fontSize: 16,
            onTap: _openPreview,
          ),
          const SizedBox(width: 6),
          Button3D(
            label: '${CoinManager.hintCost}',
            icon: Icons.lightbulb_rounded,
            color: const Color(0xFFF2A81D),
            height: 46,
            fontSize: 16,
            onTap: _useHint,
          ),
        ],
      ),
    );
  }

  Widget _previewOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => preview = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.6),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(20),
          child: PopIn(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: PictureFrame(
                    rim: AppColors.yellow,
                    rimWidth: 5,
                    radius: 18,
                    child: AspectRatio(
                      aspectRatio: puzzleAspect,
                      child: CustomPaint(painter: _CroppedImagePainter(image!)),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Tap to close',
                  textAlign: TextAlign.center,
                  style: AppText.body(15, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Opaque pause screen (plan: hide the puzzle, freeze the timer, save).
  Widget _pauseOverlay() {
    return Positioned.fill(
      child: GameBackground(
        animate: false,
        child: Center(
          child: SingleChildScrollView(
            child: PopIn(
              child: Panel3D(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const OutlinedTitle('PAUSED', size: 40),
                    const SizedBox(height: 6),
                    Text('Your puzzle is saved', style: AppText.body(15, color: AppColors.textDim)),
                    const SizedBox(height: 20),
                    Button3D(
                      label: 'RESUME',
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.green,
                      height: 60,
                      width: 250,
                      onTap: _resume,
                    ),
                    const SizedBox(height: 12),
                    Button3D(
                      label: 'SHUFFLE AGAIN',
                      icon: Icons.refresh_rounded,
                      color: AppColors.orange,
                      height: 52,
                      width: 250,
                      onTap: _restart,
                    ),
                    const SizedBox(height: 12),
                    ListenableBuilder(
                      listenable: app.settings,
                      builder: (context, _) => Button3D(
                        label: app.settings.sound ? 'SOUND: ON' : 'SOUND: OFF',
                        icon: app.settings.sound ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                        color: AppColors.blue,
                        height: 52,
                        width: 250,
                        onTap: () => app.settings.update((s) => s.sound = !s.sound),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Button3D(
                      label: 'BACK',
                      icon: Icons.arrow_back_rounded,
                      color: AppColors.purple,
                      height: 52,
                      width: 250,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(height: 12),
                    Button3D(
                      label: 'HOME',
                      icon: Icons.home_rounded,
                      color: AppColors.purple,
                      height: 52,
                      width: 250,
                      onTap: () => AppRoutes.home(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _winOverlay() {
    final s = session;
    final hasNext = s is LevelSwapSession && s.hasNext;
    final stars = s.stars(snapshot);
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.45),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: PopIn(
            child: Panel3D(
              color: const Color(0xFF2F6FE0),
              glow: AppColors.yellow,
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const FittedBox(fit: BoxFit.scaleDown, child: OutlinedTitle('CONGRATULATIONS!', size: 34)),
                  const SizedBox(height: 10),
                  StarRow(stars: stars, size: 46),
                  const SizedBox(height: 12),
                  Text(
                    '${s.title} complete in ${engine.moves} moves',
                    textAlign: TextAlign.center,
                    style: AppText.body(16, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 20),
                  if (hasNext) ...[
                    Button3D(
                      label: 'NEXT LEVEL',
                      icon: Icons.play_arrow_rounded,
                      color: AppColors.green,
                      height: 62,
                      width: 260,
                      onTap: _nextLevel,
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (s is LevelSwapSession) ...[
                    Button3D(
                      label: 'PLAY AGAIN',
                      icon: Icons.replay_rounded,
                      color: AppColors.orange,
                      height: 50,
                      width: 260,
                      onTap: () => _playLevel(s.level),
                    ),
                    const SizedBox(height: 12),
                  ],
                  Button3D(
                    label: 'LEVELS',
                    icon: Icons.grid_view_rounded,
                    color: AppColors.purple,
                    height: 50,
                    width: 260,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: 12),
                  Button3D(
                    label: 'HOME',
                    icon: Icons.home_rounded,
                    color: AppColors.purple,
                    height: 50,
                    width: 260,
                    onTap: () => AppRoutes.home(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({this.icon, this.leading, required this.label, required this.value, this.color = AppColors.yellow});

  final IconData? icon;

  /// Drawn instead of [icon] (the coin counter's money bag).
  final Widget? leading;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      decoration: BoxDecoration(
        color: const Color(0xFF123A8C).withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading ?? Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppText.body(10, weight: FontWeight.w700, color: Colors.white70),
              ),
              Text(value, style: AppText.display(17, color: color == AppColors.yellow ? Colors.white : color)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
class _SwapPainter extends CustomPainter {
  _SwapPainter(this.s) : super(repaint: s._repaint);

  final _SwapGameScreenState s;
  static final Paint _img = Paint()..filterQuality = FilterQuality.medium;

  @override
  void paint(Canvas canvas, Size size) {
    final e = s.engine;
    final b = s.board;
    final img = s.image!;
    final cw = s.cw, ch = s.ch;
    final crop = puzzleCrop(img);
    final sw = crop.width / e.cols, sh = crop.height / e.rows;
    _frame(canvas, s.base);

    canvas.save();
    canvas.clipRect(s.base);

    final grab = s.grabCell;
    final dragCells = s.dragging && grab != null ? e.cellsOfGroup(grab).toSet() : <int>{};
    final tileMin = math.min(cw, ch);
    final small = tileMin < 34;
    final gap = small ? math.max(0.8, tileMin * 0.04) : math.max(1.5, tileMin * 0.035);
    final radius = small ? 0.0 : tileMin * 0.12;
    final hi = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = small ? 1 : 2.5;
    final lo = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..strokeWidth = small ? 1 : 3;
    final shadow = Paint()..color = Colors.black.withValues(alpha: 0.25);

    void drawTile(int cell, Offset pos, {double lift = 0}) {
      final tile = e.board[cell];
      final c = e.colOf(cell), r = e.rowOf(cell);
      final jl = c > 0 && e.joinedRight(cell - 1);
      final jr = e.joinedRight(cell);
      final ju = r > 0 && e.joinedDown(cell - e.cols);
      final jd = e.joinedDown(cell);
      final rect = Rect.fromLTRB(
        pos.dx + (jl ? 0 : gap),
        pos.dy + (ju ? 0 : gap),
        pos.dx + cw - (jr ? 0 : gap),
        pos.dy + ch - (jd ? 0 : gap),
      );
      final src = Rect.fromLTWH(crop.left + (tile % e.cols) * sw, crop.top + (tile ~/ e.cols) * sh, sw, sh);
      final dst = Rect.fromLTWH(pos.dx, pos.dy, cw, ch);
      if (lift > 0) {
        canvas.drawRect(
          rect.shift(Offset(0, lift)),
          Paint()
            ..color = Colors.black.withValues(alpha: 0.35)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, lift * 0.6),
        );
      } else if (!jd) {
        canvas.drawRect(
          Rect.fromLTRB(rect.left + 1, rect.bottom - 1, rect.right - 1, rect.bottom + (small ? 1.5 : 2.5)),
          shadow,
        );
      }
      canvas.save();
      if (small) {
        canvas.clipRect(rect);
      } else {
        canvas.clipRRect(
          RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.circular(jl || ju ? 0 : radius),
            topRight: Radius.circular(jr || ju ? 0 : radius),
            bottomLeft: Radius.circular(jl || jd ? 0 : radius),
            bottomRight: Radius.circular(jr || jd ? 0 : radius),
          ),
        );
      }
      canvas.drawImageRect(img, src, dst, _img);
      // Bevel on outer edges only, so joined tiles look like one piece.
      if (!ju) canvas.drawLine(rect.topLeft + const Offset(0, 1), rect.topRight + const Offset(0, 1), hi);
      if (!jl) canvas.drawLine(rect.topLeft + const Offset(1, 0), rect.bottomLeft + const Offset(1, 0), hi);
      if (!jd) canvas.drawLine(rect.bottomLeft - const Offset(0, 1.5), rect.bottomRight - const Offset(0, 1.5), lo);
      if (!jr) canvas.drawLine(rect.topRight - const Offset(1.5, 0), rect.bottomRight - const Offset(1.5, 0), lo);
      canvas.restore();
    }

    if (s.dealing) {
      canvas.restore(); // cards may fly in from outside the board
      _paintDeal(canvas, drawTile, gap, small);
      return;
    }

    // Visible cells only (matters when zoomed into big grids).
    final c0 = ((s.base.left - b.left) / cw).floor().clamp(0, e.cols - 1);
    final c1 = ((s.base.right - b.left) / cw).ceil().clamp(0, e.cols);
    final r0 = ((s.base.top - b.top) / ch).floor().clamp(0, e.rows - 1);
    final r1 = ((s.base.bottom - b.top) / ch).ceil().clamp(0, e.rows);

    final shakeGroup = s.shakeCell != null && s.shake > 0 ? e.groupOfCell[s.shakeCell!] : null;
    for (var r = r0; r < r1; r++) {
      for (var c = c0; c < c1; c++) {
        final cell = e.cellOf(c, r);
        if (dragCells.contains(cell)) continue;
        var pos = s._cellPos(cell);
        final a = s.anims[e.board[cell]];
        if (a != null) {
          final k = Curves.easeOutCubic.transform(a.t);
          pos = Offset.lerp(Offset(b.left + a.from.dx * cw, b.top + a.from.dy * ch), pos, k)!;
        }
        if (shakeGroup != null && e.groupOfCell[cell] == shakeGroup) {
          pos += Offset(math.sin(s.shake * 30) * 6 * s.shake, 0);
        }
        drawTile(cell, pos);
      }
    }
    // Tiles still sliding in from outside the visible range.
    for (final entry in s.anims.entries) {
      final cell = e.board.indexOf(entry.key);
      final c = e.colOf(cell), r = e.rowOf(cell);
      if (c >= c0 && c < c1 && r >= r0 && r < r1) continue;
      final k = Curves.easeOutCubic.transform(entry.value.t);
      drawTile(
        cell,
        Offset.lerp(Offset(b.left + entry.value.from.dx * cw, b.top + entry.value.from.dy * ch), s._cellPos(cell), k)!,
      );
    }

    // Selected group (tap mode).
    if (s.selectedCell != null) {
      final pulse = 0.5 + 0.5 * math.sin(s.time * 7);
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 + 2 * pulse
        ..color = AppColors.yellow;
      for (final c in e.cellsOfGroup(s.selectedCell!)) {
        canvas.drawRect((s._cellPos(c) & Size(cw, ch)).deflate(gap + 1), p);
      }
    }

    // Drop target preview.
    if (dragCells.isNotEmpty) {
      final target = s._cellAt(s.finger - s.grabOffset + Offset(cw / 2, ch / 2));
      if (target != null && target != grab) {
        final ok = e.targetCells(grab!, target) != null;
        final dc = e.colOf(target) - e.colOf(grab), dr = e.rowOf(target) - e.rowOf(grab);
        final fill = Paint()..color = (ok ? AppColors.green : AppColors.red).withValues(alpha: 0.35);
        final line = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = small ? 2 : 3
          ..color = ok ? AppColors.green : AppColors.red;
        for (final c in dragCells) {
          final rect = Rect.fromLTWH(
            b.left + (e.colOf(c) + dc) * cw,
            b.top + (e.rowOf(c) + dr) * ch,
            cw,
            ch,
          ).deflate(gap);
          canvas.drawRect(rect, fill);
          canvas.drawRect(rect, line);
        }
      }
    }
    canvas.restore();

    // Dragged group on top of everything.
    if (dragCells.isNotEmpty) {
      for (final c in dragCells) {
        drawTile(c, s._dragPos(c, grab!) + const Offset(0, -6), lift: 10);
      }
    }

    // Sparkles where tiles joined.
    for (final sp in s.sparks) {
      final d = Curves.easeOut.transform(sp.t) * sp.speed;
      final p = Offset(
        b.left + (sp.pos.dx + math.cos(sp.angle) * d) * cw,
        b.top + (sp.pos.dy + math.sin(sp.angle) * d) * ch,
      );
      final r = 6 * (1 - sp.t) + 1.5;
      canvas.drawCircle(p, r * 2, Paint()..color = sp.color.withValues(alpha: 0.3 * (1 - sp.t)));
      canvas.drawCircle(p, r, Paint()..color = sp.color.withValues(alpha: 1 - sp.t));
    }

    // Finishing shine.
    if (s.shine >= 0) {
      final bb = s.base;
      final x = bb.left - bb.width * 0.4 + bb.width * 1.8 * s.shine;
      canvas.save();
      canvas.clipRect(bb);
      canvas.drawRect(
        bb,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = ui.Gradient.linear(
            Offset(x - bb.width * 0.25, bb.top),
            Offset(x + bb.width * 0.05, bb.bottom),
            [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: 0.6), Colors.white.withValues(alpha: 0)],
            const [0, 0.5, 1],
          ),
      );
      canvas.restore();
    }
  }

  /// Cards fly from a deck under the board to their cells one by one,
  /// face down, then flip over to show the picture tiles.
  void _paintDeal(Canvas canvas, void Function(int cell, Offset pos, {double lift}) drawTile, double gap, bool small) {
    final e = s.engine;
    final cw = s.cw, ch = s.ch;
    final deck = Offset(s.base.center.dx - cw / 2, s.base.bottom + 26);
    final t = s.dealT;
    final radius = small ? 2.0 : math.min(cw, ch) * 0.1;
    // Cards still waiting in the deck (a small pile).
    final waiting = e.count - ((t / s.dealGap).floor() + 1).clamp(0, e.count);
    for (var k = math.min(waiting, 5) - 1; k >= 0; k--) {
      final r = Rect.fromLTWH(deck.dx + k * 1.5, deck.dy - k * 2.5, cw, ch).deflate(gap);
      _cardBack(canvas, r, radius, small);
    }
    for (var i = 0; i < e.count; i++) {
      final start = i * s.dealGap;
      if (t < start) break;
      final target = s._cellPos(i);
      final fly = ((t - start) / _SwapGameScreenState.dealFly).clamp(0.0, 1.0);
      final k = Curves.easeOutCubic.transform(fly);
      final pos = Offset.lerp(deck, target, k)!;
      final angle = s.dealSpin[i] * (1 - k);
      final lift = math.sin(fly * math.pi) * 10;
      final flip = ((t - s.flipStart - s.flipDelay(i)) / _SwapGameScreenState.flipTime).clamp(0.0, 1.0);
      final center = pos + Offset(cw / 2, ch / 2);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final sx = math.cos(flip * math.pi).abs();
      canvas.scale(math.max(sx, 0.02), 1 + 0.06 * math.sin(flip * math.pi));
      canvas.translate(-center.dx, -center.dy);
      if (flip < 0.5) {
        final r = Rect.fromLTWH(pos.dx, pos.dy, cw, ch).deflate(gap);
        if (lift > 0.5) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(r.shift(Offset(0, lift)), Radius.circular(radius)),
            Paint()..color = Colors.black.withValues(alpha: 0.25),
          );
        }
        _cardBack(canvas, r, radius, small);
      } else {
        drawTile(i, pos);
      }
      canvas.restore();
    }
  }

  /// Our card back: white rim, blue body, a gold puzzle piece in the middle.
  void _cardBack(Canvas canvas, Rect r, double radius, bool small) {
    final rr = RRect.fromRectAndRadius(r, Radius.circular(radius));
    canvas.drawRRect(rr, Paint()..color = Colors.white);
    final inner = rr.deflate(small ? 1.2 : math.max(2.5, r.shortestSide * 0.05));
    canvas.drawRRect(
      inner,
      Paint()
        ..shader = ui.Gradient.linear(inner.outerRect.topLeft, inner.outerRect.bottomRight, const [
          Color(0xFF3D8BFF),
          Color(0xFF2253C9),
        ]),
    );
    if (small) return;
    canvas.save();
    canvas.clipRRect(inner);
    // Diagonal stripes.
    final stripe = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = r.shortestSide * 0.06;
    for (var x = r.left - r.height; x < r.right; x += r.shortestSide * 0.18) {
      canvas.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), stripe);
    }
    // Gold puzzle piece emblem.
    final piece = miniPiecePath(r.shortestSide * 0.42);
    canvas.translate(r.center.dx, r.center.dy);
    canvas.drawPath(piece.shift(const Offset(0, 2)), Paint()..color = const Color(0xFF16367F).withValues(alpha: 0.6));
    canvas.drawPath(
      piece,
      Paint()
        ..shader = ui.Gradient.linear(Offset(0, -r.shortestSide * 0.25), Offset(0, r.shortestSide * 0.25), const [
          Color(0xFFFFE27A),
          Color(0xFFFF9F1C),
        ]),
    );
    canvas.restore();
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Colors.white.withValues(alpha: 0.35),
    );
  }

  /// Golden toy frame with a cream mat behind the tiles.
  void _frame(Canvas canvas, Rect b) {
    const w = 16.0;
    final outer = RRect.fromRectAndRadius(b.inflate(w), const Radius.circular(20));
    canvas.drawRRect(
      outer.shift(const Offset(0, 12)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawRRect(outer.shift(const Offset(0, 7)), Paint()..color = const Color(0xFFC0640A));
    canvas.drawRRect(
      outer,
      Paint()
        ..shader = ui.Gradient.linear(
          outer.outerRect.topCenter,
          outer.outerRect.bottomCenter,
          const [Color(0xFFFFE27A), Color(0xFFFFB524), Color(0xFFFF9410)],
          const [0, 0.5, 1],
        ),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(outer.left + 14, outer.top + 3, outer.width - 28, 6),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );
    canvas.drawRRect(
      outer.deflate(1),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xFFFFF3C4),
    );
    const gems = [AppColors.red, AppColors.green, AppColors.blue, AppColors.violet];
    final corners = [
      b.topLeft + const Offset(-8, -8),
      b.topRight + const Offset(8, -8),
      b.bottomRight + const Offset(8, 8),
      b.bottomLeft + const Offset(-8, 8),
    ];
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(corners[i] + const Offset(0, 1.5), 6.5, Paint()..color = AppColors.darken(gems[i], 0.18));
      canvas.drawCircle(corners[i], 6.5, Paint()..color = gems[i]);
      canvas.drawCircle(corners[i] - const Offset(2, 2.3), 2.2, Paint()..color = Colors.white.withValues(alpha: 0.85));
    }
    canvas.drawRect(b.inflate(3), Paint()..color = const Color(0xFFB0560A));
    canvas.drawRect(b, Paint()..color = const Color(0xFFFFF4DC));
  }

  @override
  bool shouldRepaint(covariant _SwapPainter old) => true;
}

/// Every puzzle board is portrait (3:4) so it fills a phone screen.
const double puzzleAspect = 3 / 4;

/// The centre part of a (4:3) picture that the puzzle uses.
Rect puzzleCrop(ui.Image img) {
  final w = img.width.toDouble(), h = img.height.toDouble();
  if (w / h > puzzleAspect) {
    final cw = h * puzzleAspect;
    return Rect.fromLTWH((w - cw) / 2, 0, cw, h);
  }
  final ch = w / puzzleAspect;
  return Rect.fromLTWH(0, (h - ch) / 2, w, ch);
}

/// Draws exactly the picture the puzzle is made of (for the preview).
class _CroppedImagePainter extends CustomPainter {
  _CroppedImagePainter(this.image);

  final ui.Image image;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(image, puzzleCrop(image), Offset.zero & size, Paint()..filterQuality = FilterQuality.medium);
  }

  @override
  bool shouldRepaint(covariant _CroppedImagePainter old) => old.image != image;
}
