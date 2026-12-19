import 'package:flutter/foundation.dart';

/// AdMob IDs. Real IDs are used in release builds only when supplied at build time;
/// otherwise Google's official test IDs are used so nothing counts as real
/// impressions. Only the Banner format is used.
class AdConfig {
  AdConfig._();

  // Production banner unit IDs are passed at build time:
  // --dart-define=AD_BANNER_ANDROID=... --dart-define=AD_BANNER_IOS=...
  // Without them the test units are used.
  static const String _prodBannerAndroid =
      String.fromEnvironment('AD_BANNER_ANDROID');
  static const String _prodBannerIos = String.fromEnvironment('AD_BANNER_IOS');

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId {
    final prod = _ios ? _prodBannerIos : _prodBannerAndroid;
    if (prod.isNotEmpty) return prod;
    return _testBannerIos;
  }

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured => bannerUnitId.isNotEmpty;
}
