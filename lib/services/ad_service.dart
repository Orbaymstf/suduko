import 'package:flutter/foundation.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

/// Unity Ads yöneticisi (Banner, Geçiş ve Ödüllü Reklamlar).
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  static const String _iosGameId = '6234824';
  static const String _androidGameId = '6234825';

  bool _isInitialized = false;
  bool _isInterstitialLoaded = false;
  bool _isRewardedLoaded = false;
  int _gamesFinishedCount = 0;

  bool get isSupportedPlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get isInitialized => _isInitialized;
  bool get isInterstitialLoaded => _isInterstitialLoaded;
  bool get isRewardedLoaded => _isRewardedLoaded;

  String get gameId =>
      defaultTargetPlatform == TargetPlatform.iOS ? _iosGameId : _androidGameId;

  String get bannerPlacementId => defaultTargetPlatform == TargetPlatform.iOS
      ? 'Banner_iOS'
      : 'Banner_Android';

  String get interstitialPlacementId =>
      defaultTargetPlatform == TargetPlatform.iOS
          ? 'Interstitial_iOS'
          : 'Interstitial_Android';

  String get rewardedPlacementId => defaultTargetPlatform == TargetPlatform.iOS
      ? 'Rewarded_iOS'
      : 'Rewarded_Android';

  Future<void> init() async {
    if (!isSupportedPlatform || _isInitialized) return;

    await UnityAds.init(
      gameId: gameId,
      testMode: kDebugMode,
      onComplete: () {
        _isInitialized = true;
        loadInterstitialAd();
        loadRewardedAd();
      },
      onFailed: (error, message) {
        debugPrint('UnityAds init failed: $error - $message');
      },
    );
  }

  Future<void> loadInterstitialAd() async {
    if (!isSupportedPlatform || !_isInitialized) return;
    _isInterstitialLoaded = false;
    await UnityAds.load(
      placementId: interstitialPlacementId,
      onComplete: (_) {
        _isInterstitialLoaded = true;
      },
      onFailed: (_, error, message) {
        _isInterstitialLoaded = false;
        debugPrint('Interstitial load failed: $error - $message');
      },
    );
  }

  Future<void> loadRewardedAd() async {
    if (!isSupportedPlatform || !_isInitialized) return;
    _isRewardedLoaded = false;
    await UnityAds.load(
      placementId: rewardedPlacementId,
      onComplete: (_) {
        _isRewardedLoaded = true;
      },
      onFailed: (_, error, message) {
        _isRewardedLoaded = false;
        debugPrint('Rewarded load failed: $error - $message');
      },
    );
  }

  /// Her 2 tamamlanan/biten oyunda bir geçiş reklamı gösterir.
  Future<void> recordGameFinishedAndShowInterstitialIfReady({
    VoidCallback? onDone,
  }) async {
    _gamesFinishedCount++;
    if (!isSupportedPlatform ||
        !_isInitialized ||
        !_isInterstitialLoaded ||
        _gamesFinishedCount % 2 != 0) {
      onDone?.call();
      return;
    }

    _isInterstitialLoaded = false;
    var handled = false;
    void finishOnce() {
      if (handled) return;
      handled = true;
      loadInterstitialAd();
      onDone?.call();
    }

    await UnityAds.showVideoAd(
      placementId: interstitialPlacementId,
      onComplete: (_) => finishOnce(),
      onSkipped: (_) => finishOnce(),
      onFailed: (_, error, message) {
        debugPrint('Interstitial show failed: $error - $message');
        finishOnce();
      },
    );
  }

  /// Ödüllü reklam gösterir; yalnızca reklam sonuna kadar izlenirse [onRewarded] çağrılır.
  Future<void> showRewardedAd({
    required VoidCallback onRewarded,
    VoidCallback? onFailedOrSkipped,
  }) async {
    if (!isSupportedPlatform || !_isInitialized) {
      onFailedOrSkipped?.call();
      return;
    }

    if (!_isRewardedLoaded) {
      loadRewardedAd();
      onFailedOrSkipped?.call();
      return;
    }

    _isRewardedLoaded = false;
    var handled = false;

    await UnityAds.showVideoAd(
      placementId: rewardedPlacementId,
      onComplete: (_) {
        if (handled) return;
        handled = true;
        loadRewardedAd();
        onRewarded();
      },
      onSkipped: (_) {
        if (handled) return;
        handled = true;
        loadRewardedAd();
        onFailedOrSkipped?.call();
      },
      onFailed: (_, error, message) {
        debugPrint('Rewarded show failed: $error - $message');
        if (handled) return;
        handled = true;
        loadRewardedAd();
        onFailedOrSkipped?.call();
      },
    );
  }
}
