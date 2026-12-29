import 'dart:async';
import 'dart:io' show InternetAddress;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../data/local/local_store.dart';
import 'ad_config.dart';
import 'reward_rules.dart';

/// Loads, shows and reloads every ad in the game (Google Mobile Ads SDK).
///
/// * Banner ads are created by `BannerAdSlot`, which asks [canShowAds].
/// * One interstitial is kept preloaded. It is only shown by
///   [beforeNextPuzzle], once every [AdConfig.gamesPerInterstitial]
///   completed games, and never pays coins.
/// * One rewarded video is kept preloaded for [showRewarded]. The result says
///   whether the SDK confirmed the reward; coins are handled by the caller
///   through `RewardRules`.
///
/// Ads never block the game: if something is not loaded, the game goes on.
class AdManager extends ChangeNotifier {
  bool _started = false;
  bool _ready = false;

  /// SDK initialised and consent allows ad requests.
  bool get canShowAds => _ready;

  /// True while an interstitial or rewarded video covers the app.
  bool get fullscreenShowing => _fullscreen;
  bool _fullscreen = false;

  // Ads expire after an hour; reload a bit earlier.
  static const _maxAge = Duration(minutes: 55);

  InterstitialAd? _interstitial;
  DateTime? _interstitialAt;
  bool _interstitialLoading = false;
  int _interstitialFails = 0;
  Timer? _interstitialRetry;

  static const _gamesKey = 'ads_games_since_interstitial';
  LocalStore? _store;
  int _gamesSinceAd = 0;

  /// Games completed since the last full-screen ad.
  int get gamesSinceInterstitial => _gamesSinceAd;

  /// True once enough games are completed for the next full-screen ad.
  bool get interstitialDue => _gamesSinceAd >= AdConfig.gamesPerInterstitial;

  /// Keeps the completed-games count when the app is closed and reopened.
  void attachStore(LocalStore store) {
    _store = store;
    _gamesSinceAd = int.tryParse(store.getString(_gamesKey) ?? '') ?? 0;
  }

  void _setGames(int n) {
    _gamesSinceAd = n;
    _store?.setString(_gamesKey, '$n');
  }

  RewardedAd? _rewarded;
  DateTime? _rewardedAt;
  String? _rewardedEventId;
  Completer<bool>? _rewardedLoad;
  DateTime _rewardedLoadStart = DateTime(0);

  // On a bad connection a request can hang for a minute. After this long, a
  // new tap starts a fresh request instead of waiting for the stuck one.
  static const _stuckAfter = Duration(seconds: 10);
  int _rewardedFails = 0;
  Timer? _rewardedRetry;

  /// Why no rewarded video could be loaded. Offline, the SDK can hang without
  /// reporting any error, so the connection is then checked directly.
  Future<NoVideoReason> whyNoVideo() async {
    if (_noVideoReason == NoVideoReason.offline) return NoVideoReason.offline;
    try {
      await InternetAddress.lookup('googleads.g.doubleclick.net').timeout(const Duration(seconds: 3));
      return NoVideoReason.noVideo;
    } catch (_) {
      return NoVideoReason.offline;
    }
  }

  NoVideoReason _noVideoReason = NoVideoReason.noVideo;

  int _eventCounter = 0;

  final Completer<void> _initDone = Completer<void>();

  /// Starts consent + SDK set-up in the background. Safe to call many times.
  Future<void> init() async {
    if (_started) return _initDone.future;
    _started = true;
    if (!AdConfig.supported) {
      _initDone.complete();
      return;
    }
    try {
      await _gatherConsent();
      if (!await ConsentInformation.instance.canRequestAds()) {
        debugPrint('Ads: consent does not allow ad requests');
        return;
      }
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(
          // Families policy: only ads suitable for all ages, and every
          // request is tagged for child treatment (COPPA / Families ads).
          maxAdContentRating: MaxAdContentRating.g,
          ageRestrictedTreatment: AdConfig.childDirected
              ? AgeRestrictedTreatment.child
              : AgeRestrictedTreatment.unspecified,
          testDeviceIds: AdConfig.testDeviceIds,
        ),
      );
      await MobileAds.instance.initialize();
      _ready = true;
      if (AdConfig.usingTestIds) debugPrint('Ads: using Google TEST ad units');
      notifyListeners();
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      debugPrint('Ads: init failed: $e');
    } finally {
      if (!_initDone.isCompleted) _initDone.complete();
    }
  }

  Future<void> _gatherConsent() async {
    final done = Completer<void>();
    void finish([_]) {
      if (!done.isCompleted) done.complete();
    }

    ConsentInformation.instance.requestConsentInfoUpdate(
      // Players may be children: treat them as under the age of consent.
      ConsentRequestParameters(tagForUnderAgeOfConsent: AdConfig.childDirected),
      () => ConsentForm.loadAndShowConsentFormIfRequired(finish).whenComplete(finish),
      finish,
    );
    // The consent form waits for the player; only the network part times out.
    await done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
  }

  /// True if the player must be offered a "privacy options" button (EEA/UK).
  Future<bool> privacyOptionsRequired() async {
    if (!AdConfig.supported || !_started) return false;
    try {
      return await ConsentInformation.instance.getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  Future<void> showPrivacyOptions() async {
    final done = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((_) {
      if (!done.isCompleted) done.complete();
    });
    await done.future;
  }

  Duration _backoff(int fails) => Duration(seconds: math.min(300, 15 * (1 << math.min(fails, 5))));

  String _nextEventId() => '${DateTime.now().microsecondsSinceEpoch}-${_eventCounter++}';

  // ---- interstitial ------------------------------------------------------

  void _loadInterstitial() {
    if (!_ready || _interstitialLoading) return;
    if (_interstitial != null && DateTime.now().difference(_interstitialAt!) < _maxAge) return;
    _interstitial?.dispose();
    _interstitial = null;
    _interstitialRetry?.cancel();
    _interstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialLoading = false;
          _interstitialFails = 0;
          _interstitial = ad;
          _interstitialAt = DateTime.now();
        },
        onAdFailedToLoad: (err) {
          _interstitialLoading = false;
          debugPrint('Ads: interstitial failed to load: ${err.message}');
          _interstitialRetry = Timer(_backoff(_interstitialFails++), _loadInterstitial);
        },
      ),
    );
  }

  /// Call when a puzzle or level has just been completed. After every
  /// [AdConfig.gamesPerInterstitial] of them, [beforeNextPuzzle] shows one
  /// interstitial.
  void markPuzzleCompleted() {
    _setGames(_gamesSinceAd + 1);
    _loadInterstitial(); // replaces an ad that expired while playing
  }

  /// True when [beforeNextPuzzle] is about to show an ad, so the UI can
  /// first tell the player that an advertisement is coming (Families policy:
  /// ads must be clearly different from the game).
  bool get interstitialWillShow {
    final ad = _interstitial;
    return interstitialDue &&
        _ready &&
        !_fullscreen &&
        ad != null &&
        DateTime.now().difference(_interstitialAt!) < _maxAge;
  }

  /// Shows one interstitial if enough games were completed since the last
  /// one, and returns when it is closed. Returns at once if none is due or
  /// none is loaded, so starting the next puzzle never waits on the network;
  /// an ad that was due but not loaded stays due for the next start.
  /// Never gives coins.
  Future<void> beforeNextPuzzle() async {
    if (!interstitialDue) return;
    final ad = _interstitial;
    final fresh = ad != null && DateTime.now().difference(_interstitialAt!) < _maxAge;
    if (!_ready || _fullscreen || !fresh) {
      _loadInterstitial();
      return;
    }
    _interstitial = null; // one ad per transition, even on double taps
    final closed = Completer<void>();
    void finish() {
      if (!closed.isCompleted) closed.complete();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => _setGames(0),
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        finish();
      },
      onAdFailedToShowFullScreenContent: (a, err) {
        debugPrint('Ads: interstitial failed to show: ${err.message}');
        a.dispose();
        finish();
      },
    );
    _setFullscreen(true);
    try {
      await ad.show();
      // Safety net so a lost callback can never freeze the game.
      await closed.future.timeout(const Duration(minutes: 2), onTimeout: () {});
    } catch (e) {
      debugPrint('Ads: interstitial error: $e');
    } finally {
      _setFullscreen(false);
      _loadInterstitial();
    }
  }

  // ---- rewarded ----------------------------------------------------------

  bool get rewardedReady => _rewarded != null && DateTime.now().difference(_rewardedAt!) < _maxAge;

  void _loadRewarded() {
    if (!_ready) return;
    final pending = _rewardedLoad != null && !_rewardedLoad!.isCompleted;
    if (pending && DateTime.now().difference(_rewardedLoadStart) < _stuckAfter) return;
    if (rewardedReady) return;
    _rewarded?.dispose();
    _rewarded = null;
    _rewardedRetry?.cancel();
    _noVideoReason = NoVideoReason.noVideo;
    _rewardedLoadStart = DateTime.now();
    final load = _rewardedLoad = Completer<bool>();
    RewardedAd.load(
      adUnitId: AdConfig.rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (rewardedReady) {
            ad.dispose(); // a stuck request that answered late; one is enough
            return;
          }
          _rewardedFails = 0;
          _rewardedRetry?.cancel();
          _rewarded = ad;
          _rewardedAt = DateTime.now();
          _rewardedEventId = _nextEventId();
          // Also wakes a tap that waits on a newer request.
          for (final l in {load, _rewardedLoad!}) {
            if (!l.isCompleted) l.complete(true);
          }
          notifyListeners();
        },
        onAdFailedToLoad: (err) {
          debugPrint('Ads: rewarded failed to load (code ${err.code}): ${err.message}');
          if (!load.isCompleted) load.complete(false);
          if (load != _rewardedLoad) return; // replaced by a newer request
          _noVideoReason = NoVideoReason.fromLoadError(err.code, err.message);
          _rewardedRetry = Timer(_backoff(_rewardedFails++), _loadRewarded);
        },
      ),
    );
  }

  /// Makes sure a rewarded video is ready, loading one now if needed.
  /// Returns false if none loaded within [AdConfig.rewardedLoadTimeout]
  /// (no internet, no ad to show, ads unsupported).
  Future<bool> ensureRewardedLoaded() async {
    if (!AdConfig.supported) return false;
    if (!_initDone.isCompleted) {
      await _initDone.future.timeout(AdConfig.rewardedLoadTimeout, onTimeout: () {});
    }
    if (!_ready) return false;
    if (rewardedReady) return true;
    _rewardedRetry?.cancel();
    _loadRewarded();
    final load = _rewardedLoad;
    if (load == null) return rewardedReady;
    final ok = await load.future.timeout(AdConfig.rewardedLoadTimeout, onTimeout: () => false);
    return ok && rewardedReady;
  }

  /// Shows a rewarded video and returns how it ended. [RewardOutcome.earned]
  /// is returned only when the SDK's reward callback fired for this ad.
  Future<RewardedResult> showRewarded() async {
    if (_fullscreen) return const RewardedResult(RewardOutcome.busy);
    if (!await ensureRewardedLoaded()) return const RewardedResult(RewardOutcome.unavailable);
    if (_fullscreen) return const RewardedResult(RewardOutcome.busy);
    final ad = _rewarded!;
    final eventId = _rewardedEventId!;
    _rewarded = null;
    _rewardedEventId = null;

    var earned = false;
    final ended = Completer<RewardOutcome>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        // On some devices the reward callback lands just after the close.
        Future.delayed(const Duration(milliseconds: 400), () {
          if (!ended.isCompleted) ended.complete(earned ? RewardOutcome.earned : RewardOutcome.closedEarly);
        });
      },
      onAdFailedToShowFullScreenContent: (a, err) {
        debugPrint('Ads: rewarded failed to show: ${err.message}');
        a.dispose();
        if (!ended.isCompleted) ended.complete(RewardOutcome.failedToShow);
      },
    );
    _setFullscreen(true);
    try {
      await ad.show(onUserEarnedReward: (_, _) => earned = true);
      final outcome = await ended.future;
      return RewardedResult(outcome, eventId: eventId);
    } catch (e) {
      debugPrint('Ads: rewarded error: $e');
      return const RewardedResult(RewardOutcome.failedToShow);
    } finally {
      _setFullscreen(false);
      _loadRewarded();
    }
  }

  void _setFullscreen(bool v) {
    _fullscreen = v;
    notifyListeners();
  }
}
