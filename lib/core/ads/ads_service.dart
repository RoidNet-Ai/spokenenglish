import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

/// The five ad formats, in one place, with the caps that keep them from
/// ruining the app: an interstitial only at a natural break and not more often
/// than once a minute, an app-open ad only after the app was in the background
/// for a while, and nothing at all for Pro.
class AdsService {
  AdsService._();
  static final AdsService instance = AdsService._();

  static const Duration _minGap = Duration(seconds: 60);
  static const Duration _appOpenAfter = Duration(seconds: 30);

  bool _ready = false;
  bool _pro = false;
  DateTime? _lastInterstitial;
  DateTime? _leftForeground;

  AppOpenAd? _appOpen;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  bool _loadingAppOpen = false;
  bool _loadingInterstitial = false;
  bool _loadingRewarded = false;

  bool get enabled => AdConfig.configured && !AdConfig.captureMode;

  void setPro(bool pro) {
    _pro = pro;
    if (pro) {
      _appOpen?.dispose();
      _interstitial?.dispose();
      _rewarded?.dispose();
      _appOpen = null;
      _interstitial = null;
      _rewarded = null;
    }
  }

  Future<void> init() async {
    if (!enabled || _ready) return;
    try {
      await MobileAds.instance.initialize();
      _ready = true;
      AdConfig.adsReady.value = true;
      _loadAppOpen();
      _loadInterstitial();
      _loadRewarded();
    } catch (e) {
      if (kDebugMode) debugPrint('ads init failed: $e');
    }
  }

  void appPaused() => _leftForeground = DateTime.now();

  /// An app-open ad on the way back from the background, at most once per
  /// [_appOpenAfter] away, and never over a paywall.
  Future<void> appResumed({required bool suppress}) async {
    if (!enabled || _pro || !_ready || suppress) return;
    final left = _leftForeground;
    _leftForeground = null;
    if (left == null || DateTime.now().difference(left) < _appOpenAfter) return;
    final ad = _appOpen;
    if (ad == null) {
      _loadAppOpen();
      return;
    }
    _appOpen = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadAppOpen();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadAppOpen();
      },
    );
    await ad.show();
  }

  void _loadAppOpen() {
    if (!enabled || _pro || _loadingAppOpen || _appOpen != null) return;
    _loadingAppOpen = true;
    AppOpenAd.load(
      adUnitId: AdConfig.appOpenUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingAppOpen = false;
          _appOpen = ad;
        },
        onAdFailedToLoad: (_) => _loadingAppOpen = false,
      ),
    );
  }

  void _loadInterstitial() {
    if (!enabled || _pro || _loadingInterstitial || _interstitial != null) return;
    _loadingInterstitial = true;
    InterstitialAd.load(
      adUnitId: AdConfig.interstitialUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingInterstitial = false;
          _interstitial = ad;
        },
        onAdFailedToLoad: (_) => _loadingInterstitial = false,
      ),
    );
  }

  /// Called when the learner finishes a lesson: a natural break.
  Future<bool> showInterstitialAtBreak() async {
    if (!enabled || _pro || !_ready) return false;
    final last = _lastInterstitial;
    if (last != null && DateTime.now().difference(last) < _minGap) return false;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return false;
    }
    _interstitial = null;
    _lastInterstitial = DateTime.now();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadInterstitial();
      },
    );
    await ad.show();
    return true;
  }

  void _loadRewarded() {
    if (!enabled || _loadingRewarded || _rewarded != null) return;
    _loadingRewarded = true;
    RewardedAd.load(
      adUnitId: AdConfig.rewardedUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loadingRewarded = false;
          _rewarded = ad;
        },
        onAdFailedToLoad: (_) => _loadingRewarded = false,
      ),
    );
  }

  /// True when a rewarded ad can be shown right now.
  bool get rewardedReady => enabled && _rewarded != null;

  /// Shows the rewarded ad; [onReward] runs only when Google grants the reward.
  Future<bool> showRewarded({required VoidCallback onReward}) async {
    if (!enabled) return false;
    final ad = _rewarded;
    if (ad == null) {
      _loadRewarded();
      return false;
    }
    _rewarded = null;
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        _loadRewarded();
      },
    );
    await ad.show(onUserEarnedReward: (_, _) {
      earned = true;
      onReward();
    });
    return earned;
  }
}
