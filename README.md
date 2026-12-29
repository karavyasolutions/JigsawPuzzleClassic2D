# Jigsaw Puzzle Classic 2D

Application ID: `com.karavyasolutions.jigsawpuzzleclassic2d`

An offline jigsaw puzzle game for Android, written only in Flutter and Dart.
It follows the rules in `Jigsaw_Puzzle_Picture_Categories_Game_Plan.pdf`.

## Build and run

Requirements: Flutter 3.50+ (Dart 3.14+) and the Android SDK.

```bash
flutter pub get
flutter analyze            # static checks
flutter test test/         # unit + widget tests
flutter build apk --release
# APK: build/app/outputs/flutter-apk/app-release.apk
flutter install            # or: adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Release builds (`flutter build appbundle --release` / `flutter build apk --release`)
are signed with the upload key: `android/upload-keystore.jks` (alias `upload`),
read from `android/key.properties`. Both are git-ignored (see `android/.gitignore`).
Other release files: `android/admob.properties` (AdMob App ID) and
`android/app/google-services.json` (Firebase).

Store images (Play icon 512, feature graphic 1024x500, splash, logo) are in
`store_assets/`; `python3 -I tool/make_brand_assets.py` redraws them and the
launcher/splash icons.

## Developer tools (not part of the app)

- `flutter test tool/render_art_test.dart --dart-define=ART_OUT=/some/folder`
  renders all 48 pictures to contact sheets for review.

## Project layout

- `lib/game_engine/swap/`: the swap puzzle rules (shuffle, swap, groups of
  joined tiles, locking, hints, level grid sizes). Every mode uses it.
- `lib/features/swap/`: the game screen (drag or tap to swap, pinch zoom,
  timer, pause, preview) and the sessions for category puzzles, daily
  puzzles and numbered levels.
- `lib/game_engine/`: also the timer, scoring, image loading and
  synthesized sounds.
- `lib/features/`: one folder per screen (splash, home, categories, library,
  size select, levels, result, My Puzzles, daily, How to Play, settings,
  stats).
- `lib/art/`: all puzzle pictures, drawn in code as original vector art.
  The app uses no downloaded or copyrighted images.
- `assets/data/categories.json`: the picture catalog.
- `assets/fonts/`: Lilita One and Fredoka, both under the SIL Open Font
  License (OFL).

## Ads and coins (Google AdMob)

Uses the official `google_mobile_ads` package. Every ad unit is Google's
**test** id until real ids are passed at build time, so development builds
only show test ads.

| Where | Ad |
|---|---|
| Bottom of every screen except the splash | Banner (takes no space until loaded; small 320 x 50 on the game screen, hidden there on short landscape screens) |
| Before the next puzzle / level after a completed one (Play next, Play again, Next level, or starting any game later) | Interstitial, once every 5 completed games (`AdConfig.gamesPerInterstitial`, count is saved), never during play, never pays coins |
| "WATCH AD & EARN" (Home, Categories, Coins screen) | Rewarded video: +10 coins only when the SDK confirms the reward |
| Preview button in a game | Popup: watch a rewarded video (free), pay 10 coins, or cancel |

Code:

* `lib/core/ads/ad_config.dart`: ad ids (test ids by default).
* `lib/core/ads/ad_manager.dart`: consent (UMP), SDK set-up, preloading, showing, reloading.
* `lib/core/ads/reward_rules.dart`: what a rewarded video pays (unit tested).
* `lib/data/repositories/coin_manager.dart`: coin balance, history, one-time ids, preview unlocks.
* `lib/widgets/ads/`: banner slot, watch-ad button, popups, reward flows.
* `lib/features/coins/coin_store_screen.dart`: Coins screen (tap the coin counter on Home).

### Live and test ads

Release builds use the live ad units of "Jigsaw Puzzle Classic 2D"; debug
builds (`flutter run`) use Google's test units (`lib/core/ads/ad_config.dart`).
The AdMob App ID is in `android/admob.properties`. Never click your own live
ads: team phones are listed in `AdConfig.testDeviceIds` and get test ads.

### Google Play Families policy

* Banners sit in a neutral grey strip labelled **"Ad · ADVERTISEMENT"**,
  separated from the game's buttons (`lib/widgets/ads/banner_ad_slot.dart`).
* Every ad request uses child treatment (`ageRestrictedTreatment: child`) and
  G-rated ads only; the consent check is tagged under age of consent
  (`AdConfig.childDirected`, `lib/core/ads/ad_manager.dart`).
* Buttons that start a video always say "WATCH AD".
* Before a full-screen ad a plain grey **"Ad · ADVERTISEMENT"** notice shows
  for 1.6 s, so the ad is never mistaken for the game.
