import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../features/subscription/presentation/providers/subscription_provider.dart';
import '../ads/ad_constants.dart';

class BannerAdWidget extends ConsumerStatefulWidget {
  const BannerAdWidget({super.key});

  @override
  ConsumerState<BannerAdWidget> createState() => _BannerAdWidgetState();
}

class _BannerAdWidgetState extends ConsumerState<BannerAdWidget> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    // Delay so Riverpod providers are ready before we check entitlement.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAdIfAllowed());
  }

  void _loadAdIfAllowed() {
    if (ref.read(isSubscribedProvider)) return; // entitled — no SDK call
    _loadAd();
  }

  void _loadAd() {
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) return;
    final ad = BannerAd(
      adUnitId: AdConstants.bannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          _ad = null;
        },
      ),
    );
    ad.load();
    _ad = ad;
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Suppress ad entirely for entitled users — no SDK request, no widget.
    if (ref.watch(isSubscribedProvider)) return const SizedBox.shrink();
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return SafeArea(
      child: SizedBox(
        width: _ad!.size.width.toDouble(),
        height: _ad!.size.height.toDouble(),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}
