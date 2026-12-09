import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'interstitial_ad_policy.dart';

class InterstitialAdService {
  const InterstitialAdService._();

  static InterstitialAd? _interstitialAd;
  static bool _isLoading = false;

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
    final eligible = await InterstitialAdPolicy.onRecordSaved();
    if (!eligible) {
      preload();
      return;
    }
    await _showIfReady();
  }

  static Future<void> onExportOrBackup({
    required BuildContext context,
    required bool isProUnlocked,
  }) async {
    if (isProUnlocked || !_isMobilePlatform) return;
    final eligible = await InterstitialAdPolicy.canShowForExport();
    if (!eligible) {
      preload();
      return;
    }
    await _showIfReady();
  }

  static Future<bool> _showIfReady() async {
    final ad = _interstitialAd;
    if (ad == null) {
      preload();
      return false;
    }

    _interstitialAd = null;
    await InterstitialAdPolicy.markShown();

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
