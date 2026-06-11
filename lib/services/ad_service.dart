import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // ─── Ad Unit IDs ──────────────────────────────────────────────────────────
  // Replace these with your real AdMob IDs before release
  static String get _interstitialAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return kDebugMode
          ? 'ca-app-pub-3940256099942544/1033173712' // test
          : 'YOUR_ANDROID_INTERSTITIAL_ID';
    }
    return kDebugMode
        ? 'ca-app-pub-3940256099942544/4411468910' // test iOS
        : 'YOUR_IOS_INTERSTITIAL_ID';
  }

  static String get _rewardedAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return kDebugMode
          ? 'ca-app-pub-3940256099942544/5224354917' // test
          : 'YOUR_ANDROID_REWARDED_ID';
    }
    return kDebugMode
        ? 'ca-app-pub-3940256099942544/1712485313' // test iOS
        : 'YOUR_IOS_REWARDED_ID';
  }

  static String get _bannerAdUnitId {
    if (kIsWeb) return '';
    if (Platform.isAndroid) {
      return kDebugMode
          ? 'ca-app-pub-3940256099942544/6300978111' // test
          : 'YOUR_ANDROID_BANNER_ID';
    }
    return kDebugMode
        ? 'ca-app-pub-3940256099942544/2934735716' // test iOS
        : 'YOUR_IOS_BANNER_ID';
  }

  // ─── Cached Ads ───────────────────────────────────────────────────────────
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  BannerAd? _bannerAd;

  bool get hasInterstitial => _interstitialAd != null;
  bool get hasRewarded => _rewardedAd != null;
  bool get hasBanner => _bannerAd != null;

  // ─── Initialize ───────────────────────────────────────────────────────────
  Future<void> initialize() async {
    if (!kIsWeb) {
      await MobileAds.instance.initialize();
    }
  }

  // ─── Banner ───────────────────────────────────────────────────────────────
  Future<BannerAd?> loadBannerAd({
    required Function(BannerAd) onLoaded,
    Function(LoadAdError)? onFailed,
  }) async {
    if (kIsWeb) return null;
    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => onLoaded(ad as BannerAd),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAd = null;
          onFailed?.call(error);
        },
      ),
    );
    await _bannerAd!.load();
    return _bannerAd;
  }

  // ─── Interstitial ─────────────────────────────────────────────────────────
  Future<void> loadInterstitialAd({
    VoidCallback? onLoaded,
    Function(LoadAdError)? onFailed,
  }) async {
    if (kIsWeb) return;
    await InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          onLoaded?.call();
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          onFailed?.call(error);
        },
      ),
    );
  }

  Future<bool> showInterstitialAd({
    VoidCallback? onDismissed,
    VoidCallback? onFailed,
  }) async {
    if (_interstitialAd == null) {
      onFailed?.call();
      return false;
    }
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        onFailed?.call();
      },
    );
    await _interstitialAd!.show();
    return true;
  }

  // ─── Rewarded ─────────────────────────────────────────────────────────────
  Future<void> loadRewardedAd({
    VoidCallback? onLoaded,
    Function(LoadAdError)? onFailed,
  }) async {
    if (kIsWeb) return;
    await RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          onLoaded?.call();
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          onFailed?.call(error);
        },
      ),
    );
  }

  Future<bool> showRewardedAd({
    required Function(RewardItem reward) onRewarded,
    VoidCallback? onDismissed,
    VoidCallback? onFailed,
  }) async {
    if (_rewardedAd == null) {
      onFailed?.call();
      return false;
    }
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        onDismissed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        onFailed?.call();
      },
    );
    await _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
      onRewarded(reward);
    });
    return true;
  }

  // ─── Cleanup ──────────────────────────────────────────────────────────────
  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    _bannerAd?.dispose();
    _interstitialAd = null;
    _rewardedAd = null;
    _bannerAd = null;
  }
}