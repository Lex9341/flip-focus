import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../network/api_client.dart';

/// Set this to the product id created in Google Play Console once it
/// exists. A single non-consumable "lifetime VIP unlock" keeps the billing
/// model simple; switch to a subscription product later if needed.
const vipProductId = 'vip_lifetime';

/// Wraps the `in_app_purchase` plugin for a single VIP unlock product.
/// Entitlement is always server-verified (see /v1/billing/google/verify) -
/// [hasVip] is a locally cached read of that server decision, refreshed on
/// [initialize] and updated after each purchase, never granted client-side.
class BillingRepository extends ChangeNotifier {
  BillingRepository({
    ApiClient? apiClient,
    InAppPurchase? inAppPurchase,
    Stream<List<PurchaseDetails>>? purchaseStream,
  }) : _apiClient = apiClient ?? ApiClient.instance,
       _injectedInAppPurchase = inAppPurchase,
       // ignore: prefer_initializing_formals
       _purchaseStream = purchaseStream;

  static final instance = BillingRepository();

  final ApiClient _apiClient;
  final InAppPurchase? _injectedInAppPurchase;
  final Stream<List<PurchaseDetails>>? _purchaseStream;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  /// Lazy so tests that inject [_purchaseStream] and never trigger a real
  /// purchase flow don't touch `InAppPurchase.instance` at all - accessing it
  /// eagerly starts a platform store connection, which has no test double.
  InAppPurchase get _inAppPurchase =>
      _injectedInAppPurchase ?? InAppPurchase.instance;

  bool hasVip = false;
  bool isPurchasing = false;
  String? lastError;

  Future<void> initialize() async {
    // Entitlement is account-based, not platform-based, so check it even on
    // platforms without a store (e.g. a desktop build) - a VIP unlock
    // purchased on Android should still show as unlocked there.
    await refreshEntitlement();
    if (_purchaseStream != null || await _isStoreAvailable()) {
      _subscription ??= (_purchaseStream ?? _inAppPurchase.purchaseStream)
          .listen(handlePurchaseUpdates);
    }
  }

  Future<bool> _isStoreAvailable() async {
    try {
      return await _inAppPurchase.isAvailable();
    } on Object {
      return false;
    }
  }

  Future<void> refreshEntitlement() async {
    try {
      final response = await _apiClient.dio.get<Map<String, dynamic>>(
        '/v1/billing/entitlement',
      );
      hasVip = response.data?['hasEntitlement'] == true;
      notifyListeners();
    } on Object {
      // Best-effort; keep whatever hasVip was last known to be.
    }
  }

  Future<void> purchaseVip() async {
    if (!await _inAppPurchase.isAvailable()) {
      lastError = 'The store is not available on this device.';
      notifyListeners();
      return;
    }
    final response = await _inAppPurchase.queryProductDetails({vipProductId});
    if (response.productDetails.isEmpty) {
      lastError = 'VIP is not available for purchase yet.';
      notifyListeners();
      return;
    }
    isPurchasing = true;
    lastError = null;
    notifyListeners();
    await _inAppPurchase.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: response.productDetails.first),
    );
  }

  @visibleForTesting
  Future<void> handlePurchaseUpdates(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          break;
        case PurchaseStatus.error:
          isPurchasing = false;
          lastError = purchase.error?.message ?? 'Purchase failed.';
          notifyListeners();
        case PurchaseStatus.canceled:
          isPurchasing = false;
          notifyListeners();
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyWithServer(purchase);
      }
      if (purchase.pendingCompletePurchase) {
        await _inAppPurchase.completePurchase(purchase);
      }
    }
  }

  Future<void> _verifyWithServer(PurchaseDetails purchase) async {
    try {
      final response = await _apiClient.dio.post<Map<String, dynamic>>(
        '/v1/billing/google/verify',
        data: {
          'productId': purchase.productID,
          'purchaseToken': purchase.verificationData.serverVerificationData,
        },
      );
      hasVip = response.data?['status'] == 'active';
      lastError = null;
    } on Object {
      lastError =
          'Could not verify the purchase with the server yet. It will be '
          'retried the next time the app checks entitlement.';
    } finally {
      isPurchasing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}
