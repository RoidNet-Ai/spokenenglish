import 'package:flutter/foundation.dart';

/// AdMob unit ids, supplied at build time.
///
/// A release build without real unit ids shows no ads at all: no test unit is
/// ever used as a fallback, because a test creative in a shipped app is both a
/// policy problem and a lie to the user.
///
/// The only place Google's public test units may appear is the proof path,
/// which `ADMOB_PROOF` turns on and `!kReleaseMode` keeps out of a release.
class AdConfig {
  AdConfig._();

  static const String _bannerAndroid = String.fromEnvironment('AD_BANNER_ANDROID');
  static const String _bannerIos = String.fromEnvironment('AD_BANNER_IOS');
  static const String _interstitialAndroid =
      String.fromEnvironment('AD_INTERSTITIAL_ANDROID');
  static const String _interstitialIos =
      String.fromEnvironment('AD_INTERSTITIAL_IOS');
  static const String _appOpenAndroid = String.fromEnvironment('AD_APPOPEN_ANDROID');
  static const String _appOpenIos = String.fromEnvironment('AD_APPOPEN_IOS');
  static const String _nativeAndroid = String.fromEnvironment('AD_NATIVE_ANDROID');
  static const String _nativeIos = String.fromEnvironment('AD_NATIVE_IOS');
  static const String _rewardedAndroid =
      String.fromEnvironment('AD_REWARDED_ANDROID');
  static const String _rewardedIos = String.fromEnvironment('AD_REWARDED_IOS');

  /// Google's public test units, for the emulator ads proof only.
  static const bool _proof = bool.fromEnvironment('ADMOB_PROOF') && !kReleaseMode;
  static const String _testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const String _testNative = 'ca-app-pub-3940256099942544/2247696110';
  static const String _testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  /// Store frames and the screenshot harness run with CAPTURE_MODE so a picture
  /// of the app can never contain an ad creative.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String _unit(String real, String test) {
    if (captureMode) return '';
    if (real.isNotEmpty) return real;
    if (_proof) return test;
    return '';
  }

  static String get bannerUnitId =>
      _unit(_ios ? _bannerIos : _bannerAndroid, _testBanner);
  static String get interstitialUnitId =>
      _unit(_ios ? _interstitialIos : _interstitialAndroid, _testInterstitial);
  static String get appOpenUnitId =>
      _unit(_ios ? _appOpenIos : _appOpenAndroid, _testAppOpen);
  static String get nativeUnitId =>
      _unit(_ios ? _nativeIos : _nativeAndroid, _testNative);
  static String get rewardedUnitId =>
      _unit(_ios ? _rewardedIos : _rewardedAndroid, _testRewarded);

  /// True when this build can show all five formats.
  static bool get configured =>
      !captureMode &&
      bannerUnitId.isNotEmpty &&
      interstitialUnitId.isNotEmpty &&
      appOpenUnitId.isNotEmpty &&
      nativeUnitId.isNotEmpty &&
      rewardedUnitId.isNotEmpty;

  /// Consent can finish after the first frame; the banner listens to this.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);
}
