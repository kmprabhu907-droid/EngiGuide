import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class MonetizationService {
  static final MonetizationService _instance = MonetizationService._internal();
  factory MonetizationService() => _instance;
  MonetizationService._internal();

  bool _isInitialized = false;

  // Test Ad Unit IDs provided by Google AdMob
  static const String bannerAdUnitIdAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String interstitialAdUnitIdAndroid = 'ca-app-pub-3940256099942544/1033173712';

  Future<void> initializeAdMob() async {
    if (kIsWeb || _isInitialized) return;
    try {
      await MobileAds.instance.initialize();
      _isInitialized = true;
      debugPrint('AdMob successfully initialized');
    } catch (e) {
      debugPrint('AdMob initialization error: $e');
    }
  }

  // Interstitial Ad Loader
  InterstitialAd? _interstitialAd;

  void loadInterstitialAd() {
    if (kIsWeb) return;
    InterstitialAd.load(
      adUnitId: interstitialAdUnitIdAndroid,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          debugPrint('Interstitial ad loaded');
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial ad failed to load: $error');
          _interstitialAd = null;
        },
      ),
    );
  }

  void showInterstitialAdIfLoaded() {
    if (kIsWeb) return;
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
    }
  }

  // Google Play Billing Tier Check (Mock / In-App Purchase logic)
  Future<bool> processPremiumPurchase(String packageId) async {
    // Simulates Google Play Billing digital checkout
    await Future.delayed(const Duration(seconds: 1));
    return true; // Successfully upgraded to Premium
  }
}
