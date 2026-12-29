import 'dart:async';
import 'dart:math' as math;

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_config.dart';
import '../../data/app_state.dart';

/// Banner for the bottom of a screen (every screen except the splash).
///
/// Takes no space until an ad has loaded, so it never covers buttons; put
/// it below the screen's content in a Column (not on top of it). On failure
/// it stays hidden and keeps retrying, less and less often.
class BannerAdSlot extends StatefulWidget {
  const BannerAdSlot({super.key, this.compact = false});

  /// For the game screen: a small 320 x 50 banner, and none at all on short
  /// (landscape phone) screens, so the puzzle board stays big enough to play.
  final bool compact;

  static const _minCompactHeight = 500.0;

  @override
  State<BannerAdSlot> createState() => _BannerAdSlotState();
}

class _BannerAdSlotState extends State<BannerAdSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _loading = false;
  int _fails = 0;
  int _width = 0;
  bool _tooShort = false;
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    if (AdConfig.supported) app.ads.addListener(_onAds);
  }

  void _onAds() {
    if (mounted && app.ads.canShowAds && _ad == null) _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screen = MediaQuery.sizeOf(context);
    final w = screen.width.truncate();
    final short = widget.compact && screen.height < BannerAdSlot._minCompactHeight;
    if (w != _width || short != _tooShort) {
      _width = w;
      _tooShort = short;
      _retry?.cancel();
      if (_ad != null) {
        _ad!.dispose();
        _ad = null;
        _loaded = false;
        _loading = false; // a disposed ad never calls back
      }
      _load();
    }
  }

  Future<void> _load() async {
    if (!AdConfig.supported || !app.ads.canShowAds || _loading || _ad != null) return;
    if (_width <= 0 || _tooShort) return;
    _loading = true;
    final width = _width;
    final AdSize? size = widget.compact ? AdSize.banner : await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) {
      _loading = false;
      return;
    }
    if (width != _width) {
      // Rotated while waiting for the size: start again with the new width.
      _loading = false;
      return _load();
    }
    final ad = BannerAd(
      adUnitId: AdConfig.bannerId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted || ad != _ad) return; // already disposed
          _loading = false;
          _fails = 0;
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, err) {
          debugPrint('Ads: banner failed to load: ${err.message}');
          if (!mounted || ad != _ad) return; // already disposed
          ad.dispose();
          _loading = false;
          setState(() {
            _ad = null;
            _loaded = false;
          });
          _fails++;
          _retry = Timer(Duration(seconds: math.min(300, 20 * _fails)), _load);
        },
      ),
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _retry?.cancel();
    if (AdConfig.supported) app.ads.removeListener(_onAds);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      child: (!_loaded || ad == null)
          ? const SizedBox(width: double.infinity)
          : Container(
              // Families policy: the ad must be clearly different from the
              // game. Neutral grey frame (none of the game's colours or 3D
              // style), a gap above it, and a visible "Advertisement" label.
              width: double.infinity,
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.fromLTRB(0, 3, 0, 4),
              decoration: const BoxDecoration(
                color: Color(0xFFE9E9EE),
                border: Border(top: BorderSide(color: Color(0xFF9E9EA8), width: 1.5)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: 'Advertisement',
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 0, 10, 3),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: const Color(0xFF5F5F6B),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'Ad',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'ADVERTISEMENT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                              color: Color(0xFF5F5F6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: ad.size.width.toDouble(),
                    height: ad.size.height.toDouble(),
                    child: AdWidget(ad: ad),
                  ),
                ],
              ),
            ),
    );
  }
}
