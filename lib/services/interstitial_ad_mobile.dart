import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

class InterstitialAdService {
  const InterstitialAdService._();

  static const Duration _minCooldown = Duration(minutes: 3);
  static const int _savesBetweenAds = 2;

  static InterstitialAd? _interstitialAd;
  static bool _isLoading = false;
  static DateTime? _lastShownAt;
  static int _saveCounter = 0;

  static bool get _isMobilePlatform => Platform.isAndroid || Platform.isIOS;

  static void preload() {
    if (!_isMobilePlatform || _isLoading || _interstitialAd != null) return;
    final unitId = AdConfig.resolveInterstitialUnitId(isIos: Platform.isIOS);
    if (unitId == null || unitId.isEmpty) return;

    _isLoading = true;
    InterstitialAd.load(
      adUnitId: unitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _interstitialAd = ad;
          ad.setImmersiveMode(true);
        },
        onAdFailedToLoad: (_) {
          _isLoading = false;
          _interstitialAd = null;
        },
      ),
    );
  }

  static Future<void> onRecordSaved({
    required BuildContext context,
    required bool isProUnlocked,
  }) async {
    if (isProUnlocked || !_isMobilePlatform) return;
    _saveCounter++;
    if (_saveCounter < _savesBetweenAds) {
      preload();
      return;
    }
    final shown = await _showIfReady();
    if (shown) {
      _saveCounter = 0;
    }
  }

  static Future<void> onExportOrBackup({
    required BuildContext context,
    required bool isProUnlocked,
  }) async {
    if (isProUnlocked || !_isMobilePlatform) return;
    await _showIfReady();
  }

  static Future<bool> _showIfReady() async {
    final now = DateTime.now();
    if (_lastShownAt != null && now.difference(_lastShownAt!) < _minCooldown) {
      return false;
    }

    final ad = _interstitialAd;
    if (ad == null) {
      preload();
      return false;
    }

    _interstitialAd = null;
    _lastShownAt = now;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissed) {
        dismissed.dispose();
        preload();
      },
      onAdFailedToShowFullScreenContent: (failed, _) {
        failed.dispose();
        preload();
      },
    );

    await ad.show();
    return true;
  }
}
