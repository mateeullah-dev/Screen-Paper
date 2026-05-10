import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_constants.dart';

class InterstitialAdHelper {
  InterstitialAd? _ad;

  void load() {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    InterstitialAd.load(
      adUnitId: AdConstants.interstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _ad = ad;
          _ad!.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _ad = null;
              load();
            },
            onAdFailedToShowFullScreenContent: (ad, _) {
              ad.dispose();
              _ad = null;
              load();
            },
          );
        },
        onAdFailedToLoad: (_) => _ad = null,
      ),
    );
  }

  void show() => _ad?.show();
}

final interstitialAdHelperProvider = Provider<InterstitialAdHelper>((ref) {
  final helper = InterstitialAdHelper();
  helper.load();
  return helper;
});
