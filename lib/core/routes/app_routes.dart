import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../data/app_state.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/coins/coin_store_screen.dart';
import '../../features/daily_puzzle/daily_puzzle_screen.dart';
import '../../features/difficulty/size_select_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/my_puzzles/my_puzzles_screen.dart';
import '../../features/picture_library/picture_library_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/swap/swap_game_screen.dart';
import '../../features/swap/swap_levels_screen.dart';
import '../../features/swap/swap_session.dart';
import '../../features/tutorial/how_to_play_screen.dart';
import '../../models/category_model.dart';
import '../../models/progress_model.dart';
import '../../models/puzzle_model.dart';
import '../../widgets/ads/ad_dialogs.dart';
import '../../widgets/common/ui_kit.dart';

/// Screen flow (plan, section 8):
/// Splash -> Home -> Categories -> Picture Library -> Size Select -> Gameplay
/// -> Result. Daily, My Puzzles, How to Play and Settings open from Home.
class AppRoutes {
  AppRoutes._();

  static Future<T?> push<T>(BuildContext context, Widget page) => Navigator.of(context).push<T>(GameRoute<T>(page));

  static void home(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(GameRoute(const HomeScreen()), (_) => false);
  }

  static Future<void> categories(BuildContext context) => push(context, const CategoriesScreen());

  static Future<void> library(BuildContext context, String categoryId) =>
      push(context, PictureLibraryScreen(categoryId: categoryId));

  static Future<void> sizeSelect(BuildContext context, PictureInfo picture) =>
      push(context, SizeSelectScreen(picture: picture));

  static Future<void> daily(BuildContext context) => push(context, const DailyPuzzleScreen());
  static Future<void> myPuzzles(BuildContext context) => push(context, const MyPuzzlesScreen());
  static Future<void> howToPlay(BuildContext context) => push(context, const HowToPlayScreen());
  static Future<void> settings(BuildContext context) => push(context, const SettingsScreen());
  static Future<void> stats(BuildContext context) => push(context, const StatsScreen());
  static Future<void> swapLevels(BuildContext context) => push(context, const SwapLevelsScreen());
  static Future<void> coins(BuildContext context) => push(context, const CoinStoreScreen());

  /// Starts a fresh puzzle (new seed).
  static Future<void> startNew(
    BuildContext context,
    PictureInfo picture,
    Difficulty difficulty, {
    GameMode mode = GameMode.free,
    bool rotation = false,
    String? dailyDate,
    bool replace = false,
  }) {
    final config = PuzzleConfig(
      pictureId: picture.id,
      difficulty: difficulty,
      seed: math.Random().nextInt(0x7FFFFFFF),
      mode: mode,
      rotation: rotation,
      dailyDate: dailyDate,
    );
    return play(context, config, picture, replace: replace);
  }

  static Future<void> resume(BuildContext context, SavedGame save, {bool replace = false}) {
    final picture = app.catalog.picture(save.config.pictureId);
    if (picture == null) return Future.value();
    return play(context, save.config, picture, save: save, replace: replace);
  }

  /// Opens the game. If a puzzle was completed since the last ad, one
  /// interstitial shows first (never during play, never paying coins).
  static Future<void> play(
    BuildContext context,
    PuzzleConfig config,
    PictureInfo picture, {
    SavedGame? save,
    bool replace = false,
  }) async {
    if (_opening) return; // double tap on a start button
    _opening = true;
    try {
      final nav = Navigator.of(context);
      if (app.ads.interstitialWillShow) {
        await showAdBreakNotice(context);
        if (!context.mounted) return;
      }
      await app.ads.beforeNextPuzzle();
      if (!context.mounted) return;
      final page = SwapGameScreen(
        session: PuzzleSwapSession(config: config, picture: picture, saved: save),
      );
      final route = replace ? nav.pushReplacement(GameRoute(page)) : nav.push(GameRoute(page));
      _opening = false;
      await route;
    } finally {
      _opening = false;
    }
  }

  static bool _opening = false;

  /// Opens a numbered level, with the same interstitial rule as [play].
  static Future<void> playLevel(BuildContext context, int level, {bool replace = false}) async {
    if (_opening) return;
    _opening = true;
    try {
      final nav = Navigator.of(context);
      if (app.ads.interstitialWillShow) {
        await showAdBreakNotice(context);
        if (!context.mounted) return;
      }
      await app.ads.beforeNextPuzzle();
      if (!context.mounted) return;
      final page = SwapGameScreen(session: LevelSwapSession(level));
      final route = replace ? nav.pushReplacement(GameRoute(page)) : nav.push(GameRoute(page));
      _opening = false;
      await route;
    } finally {
      _opening = false;
    }
  }
}
