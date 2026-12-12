import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Product IDs configured in Google Play Console (Billing 8.0.0).
class StoreProducts {
  StoreProducts._();

  static const String removeAds = 'remove_ads';
  static const String extraLives5 = 'extra_lives_5';
  static const String starterPack = 'starter_pack';
}

/// Manages Play Billing 8.0.0 purchases, AdMob rewarded/interstitial ads,
/// extra lives, and ad personalization preferences.
class MonetizationService extends ChangeNotifier {
  MonetizationService(this._prefs);

  final SharedPreferences _prefs;

  static const _billingChannel = MethodChannel('com.zombified.game/billing');
  static const _adsChannel = MethodChannel('com.zombified.game/ads');

  static const _kAdsRemoved = 'zombified.adsRemoved';
  static const _kExtraLives = 'zombified.extraLives';
  static const _kPersonalizedAds = 'zombified.personalizedAds';

  bool _adsRemoved = false;
  int _extraLives = 1;
  bool _personalizedAds = true;
  bool _busy = false;
  String? _statusMessage;
  Map<String, String> _storePrices = {};

  bool get adsRemoved => _adsRemoved;
  int get extraLives => _extraLives;
  bool get personalizedAds => _personalizedAds;
  bool get busy => _busy;
  String? get statusMessage => _statusMessage;

  String priceFor(String productId, String fallback) {
    final p = _storePrices[productId];
    return (p != null && p.isNotEmpty) ? p : fallback;
  }

  Future<void> load() async {
    _billingChannel.setMethodCallHandler(_handleBillingCallback);
    _adsRemoved = _prefs.getBool(_kAdsRemoved) ?? false;
    _extraLives = _prefs.getInt(_kExtraLives) ?? 1;
    _personalizedAds = _prefs.getBool(_kPersonalizedAds) ?? true;
    notifyListeners();

    await _syncPersonalizedAds();
    await refreshStoreProducts();
  }

  Future<void> refreshStoreProducts() async {
    try {
      final list = await _billingChannel.invokeMethod<List<dynamic>>('queryProducts');
      if (list != null) {
        final next = <String, String>{};
        for (final item in list) {
          if (item is Map) {
            final id = item['id']?.toString();
            final price = item['price']?.toString();
            if (id != null && price != null && price.isNotEmpty) {
              next[id] = price;
            }
          }
        }
        _storePrices = next;
        notifyListeners();
      }
    } on MissingPluginException {
      // Running in unit/widget tests or non-Android platform.
    } on PlatformException {
      // Billing service unavailable offline.
    }
  }

  Future<void> _handleBillingCallback(MethodCall call) async {
    switch (call.method) {
      case 'onPurchaseCompleted':
        final args = call.arguments as Map?;
        final products = (args?['products'] as List?)?.map((e) => e.toString()).toList() ?? [];
        await _grantProducts(products);
        _busy = false;
        _statusMessage = 'Purchase completed!';
        notifyListeners();
      case 'onPurchaseCancelled':
        _busy = false;
        _statusMessage = 'Purchase cancelled.';
        notifyListeners();
      case 'onPurchaseError':
        final args = call.arguments as Map?;
        _busy = false;
        _statusMessage = args?['message']?.toString() ?? 'Purchase failed.';
        notifyListeners();
    }
  }

  Future<void> _grantProducts(List<String> products) async {
    for (final id in products) {
      if (id == StoreProducts.removeAds) {
        _adsRemoved = true;
        await _prefs.setBool(_kAdsRemoved, true);
      } else if (id == StoreProducts.extraLives5) {
        _extraLives += 5;
        await _prefs.setInt(_kExtraLives, _extraLives);
      } else if (id == StoreProducts.starterPack) {
        _adsRemoved = true;
        _extraLives += 5;
        await _prefs.setBool(_kAdsRemoved, true);
        await _prefs.setInt(_kExtraLives, _extraLives);
      }
    }
    notifyListeners();
  }

  Future<bool> buyProduct(String productId) async {
    _busy = true;
    _statusMessage = null;
    notifyListeners();
    try {
      await _billingChannel.invokeMethod('purchase', {'productId': productId});
      return true;
    } on MissingPluginException {
      _busy = false;
      _statusMessage = 'Store is only available on Android devices.';
      notifyListeners();
      return false;
    } on PlatformException catch (e) {
      _busy = false;
      _statusMessage = e.message ?? 'Unable to start purchase.';
      notifyListeners();
      return false;
    }
  }

  Future<List<String>> restorePurchases() async {
    _busy = true;
    _statusMessage = null;
    notifyListeners();
    try {
      final restored = await _billingChannel.invokeMethod<List<dynamic>>('restorePurchases');
      final ids = restored?.map((e) => e.toString()).toList() ?? [];
      if (ids.contains(StoreProducts.removeAds) || ids.contains(StoreProducts.starterPack)) {
        _adsRemoved = true;
        await _prefs.setBool(_kAdsRemoved, true);
      }
      _busy = false;
      _statusMessage = ids.isEmpty ? 'No previous purchases found.' : 'Purchases restored!';
      notifyListeners();
      return ids;
    } on MissingPluginException {
      _busy = false;
      _statusMessage = 'Restore is only available on Android devices.';
      notifyListeners();
      return [];
    } on PlatformException catch (e) {
      _busy = false;
      _statusMessage = e.message ?? 'Restore failed.';
      notifyListeners();
      return [];
    }
  }

  Future<bool> consumeExtraLife() async {
    if (_extraLives <= 0) return false;
    _extraLives--;
    await _prefs.setInt(_kExtraLives, _extraLives);
    notifyListeners();
    return true;
  }

  Future<void> addExtraLives(int count) async {
    if (count <= 0) return;
    _extraLives += count;
    await _prefs.setInt(_kExtraLives, _extraLives);
    notifyListeners();
  }

  Future<bool> isRewardedAdReady() async {
    try {
      return await _adsChannel.invokeMethod<bool>('isRewardedReady') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Shows a rewarded ad and returns true if the user earned the reward.
  Future<bool> watchRewardedAd() async {
    try {
      final earned = await _adsChannel.invokeMethod<bool>('showRewardedAd') ?? false;
      return earned;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> watchAdForExtraLife() async {
    final earned = await watchRewardedAd();
    if (earned) {
      await addExtraLives(1);
    }
    return earned;
  }

  Future<void> showInterstitialIfAllowed() async {
    if (_adsRemoved) return;
    try {
      await _adsChannel.invokeMethod('showInterstitialAd');
    } on MissingPluginException {
      // Ignore in test/desktop environments.
    } on PlatformException {
      // Ignore ad load failures.
    }
  }

  Future<void> setPersonalizedAds(bool value) async {
    _personalizedAds = value;
    await _prefs.setBool(_kPersonalizedAds, value);
    notifyListeners();
    await _syncPersonalizedAds();
  }

  Future<void> _syncPersonalizedAds() async {
    try {
      await _adsChannel.invokeMethod('setPersonalizedAds', {'personalized': _personalizedAds});
    } on MissingPluginException {
      // Ignore in tests.
    } on PlatformException {
      // Ignore.
    }
  }

  void clearStatus() {
    _statusMessage = null;
    notifyListeners();
  }
}
