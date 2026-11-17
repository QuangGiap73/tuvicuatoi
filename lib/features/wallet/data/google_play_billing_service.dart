import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

import '../domain/google_play_products.dart';

class GooglePlayBillingService {
  GooglePlayBillingService({InAppPurchase? client})
    : _client = client ?? InAppPurchase.instance;

  final InAppPurchase _client;

  Stream<List<PurchaseDetails>> get purchases => _client.purchaseStream;

  Future<bool> isAvailable() => _client.isAvailable();

  Future<ProductDetailsResponse> loadProducts() =>
      _client.queryProductDetails(GooglePlayProducts.allIds);

  Future<bool> buyCoinProduct(ProductDetails product) => _client.buyConsumable(
    purchaseParam: PurchaseParam(productDetails: product),
    autoConsume: false,
  );

  Future<bool> buyMembership(ProductDetails product) => _client
      .buyNonConsumable(purchaseParam: PurchaseParam(productDetails: product));

  Future<void> complete(
    PurchaseDetails purchase, {
    required bool consumable,
  }) async {
    if (consumable && defaultTargetPlatform == TargetPlatform.android) {
      final addition = _client
          .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
      final result = await addition.consumePurchase(purchase);
      if (result.responseCode.name != 'ok') {
        throw StateError(
          'Google Play không thể consume giao dịch: '
          '${result.debugMessage}',
        );
      }
      return;
    }
    // StoreKit transactions, including consumables and non-renewing
    // subscriptions, must be finished only after backend verification.
    if (purchase.pendingCompletePurchase) {
      await _client.completePurchase(purchase);
    }
  }
}
