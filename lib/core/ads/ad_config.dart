import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';

/// AdMob ids for "Jigsaw Puzzle Classic 2D".
///
/// Release builds (Play Store APK / AAB) use the real AdMob ad units.
/// Debug builds (`flutter run`) use Google's official test units, so the
/// team can never click its own live ads by mistake.
/// The AdMob App ID (ca-app-pub-7687233197856980~4980256981) lives in
/// android/admob.properties and goes into AndroidManifest.xml from Gradle.
class AdConfig {
  AdConfig._();

  /// True in release builds: live ads.
  static const bool live = kReleaseMode;

  // Live ad units (AdMob console, app "Jigsaw Puzzle Classic 2D").
  static const liveBannerId = 'ca-app-pub-7687233197856980/1041011975';
  static const liveInterstitialId = 'ca-app-pub-7687233197856980/7810113653'; // full screen
  static const liveRewardedId = 'ca-app-pub-7687233197856980/1701513642';

  // Google's public test ids (https://developers.google.com/admob/android/test-ads).
  static const testBannerId = 'ca-app-pub-3940256099942544/9214589741';
  static const testInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const testRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  static String get bannerId => live ? liveBannerId : testBannerId;
  static String get interstitialId => live ? liveInterstitialId : testInterstitialId;
  static String get rewardedId => live ? liveRewardedId : testRewardedId;

  /// True when this build requests Google's test units.
  static bool get usingTestIds => !live;

  /// Hashed ids of phones that must get test ads even with real unit ids
  /// (AdMob prints the id in logcat on first request:
  /// "Use RequestConfiguration.Builder().setTestDeviceIds(...)").
  static const List<String> testDeviceIds = [
    "9A755EB38BEE6301C666E8BD719F3CF3", // team phone Samsung A23, release (upload key) builds
    "15BC880E44AC8FB3A0D173DE4A77721D", // same phone, debug-key builds
  ];

  /// Google Play Families policy: this is a kids / family game, so every ad
  /// request is sent with child treatment (COPPA / Families), only G-rated
  /// ads are allowed, and the consent check treats players as under the age
  /// of consent. Keep this true while the app is in the Families program.
  static const bool childDirected = true;

  /// Ads run on Android only (not in unit tests or other platforms).
  static bool get supported => !kIsWeb && Platform.isAndroid;

  /// One full-screen ad after this many completed games.
  static const gamesPerInterstitial = 5;

  /// How long a tap on "watch ad" waits for a video to load before giving up.
  static const rewardedLoadTimeout = Duration(seconds: 12);
}
