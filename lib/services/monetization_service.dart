import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Monetization wiring. Test ad unit IDs are used until production IDs are supplied.
class MonetizationService {
  MonetizationService._();
  static final MonetizationService instance = MonetizationService._();
  static const removeAdsId = 'missing_pieces_remove_ads';
  static const premiumNaturePackId = 'missing_pieces_premium_nature_pack';
  static const testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const testRewardedId = 'ca-app-pub-3940256099942544/5224354917';

  final InAppPurchase billing = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  final ValueNotifier<bool> adsRemoved = ValueNotifier(false);
  final ValueNotifier<bool> premiumPackOwned = ValueNotifier(false);
  final ValueNotifier<List<ProductDetails>> products = ValueNotifier([]);

  Future<void> initialize() async {
    await MobileAds.instance.initialize();
    if (!await billing.isAvailable()) return;
    _purchaseSub ??= billing.purchaseStream.listen(_handlePurchases, onError: (Object e) {
      debugPrint('Purchase stream error: $e');
    });
    final response = await billing.queryProductDetails({removeAdsId, premiumNaturePackId});
    products.value = response.productDetails;
    if (response.error != null) debugPrint('Billing query: ${response.error}');
    await restorePurchases();
  }

  Future<void> restorePurchases() async {
    if (await billing.isAvailable()) await billing.restorePurchases();
  }

  Future<void> buy(ProductDetails product) async {
    await billing.buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));
  }

  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased || p.status == PurchaseStatus.restored) {
        // Production: validate purchaseToken on a trusted backend before granting entitlement.
        // This client-only fallback is suitable for sandbox wiring, not fraud-resistant release.
        if (p.productID == removeAdsId) adsRemoved.value = true;
        if (p.productID == premiumNaturePackId) premiumPackOwned.value = true;
      }
      if (p.pendingCompletePurchase) await billing.completePurchase(p);
    }
  }

  BannerAd createTestBanner({required void Function(Ad) onLoaded, required void Function(Ad, LoadAdError) onFailed}) {
    return BannerAd(
      adUnitId: testBannerId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(onAdLoaded: onLoaded, onAdFailedToLoad: onFailed),
    )..load();
  }

  RewardedAd? _rewarded;
  Future<bool> showTestRewarded({required VoidCallback onReward}) async {
    final completer = Completer<bool>();
    await RewardedAd.load(
      adUnitId: testRewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _rewarded = null;
              if (!completer.isCompleted) completer.complete(false);
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _rewarded = null;
              if (!completer.isCompleted) completer.complete(false);
            },
          );
          ad.show(onUserEarnedReward: (_, __) {
            onReward();
            if (!completer.isCompleted) completer.complete(true);
          });
        },
        onAdFailedToLoad: (error) {
          debugPrint('Reward ad: $error');
          if (!completer.isCompleted) completer.complete(false);
        },
      ),
    );
    return completer.future;
  }

  Future<void> dispose() async {
    await _purchaseSub?.cancel();
    _rewarded?.dispose();
    adsRemoved.dispose();
    premiumPackOwned.dispose();
    products.dispose();
  }
}
