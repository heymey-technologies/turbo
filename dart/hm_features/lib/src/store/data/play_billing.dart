import 'dart:async';

import 'package:in_app_purchase/in_app_purchase.dart';

import 'checkout.dart';

/// A Google Play purchase the server still has to check (docs/playstore/billing.md).
class PlayPurchase {
  const PlayPurchase({
    required this.productId,
    required this.purchaseToken,
    required this.pending,
    this.raw,
  });

  final String productId;
  final String purchaseToken;

  /// Play has not finished the payment yet (for example a slow UPI payment).
  final bool pending;

  /// The plugin's object, needed to finish the purchase.
  final Object? raw;
}

/// Google Play Billing for the Play Store build. One-time products only; the server grants, never the app.
abstract interface class PlayBillingPort {
  /// Opens Play's purchase sheet. [accountId] (the HeyMey user id) is stored on the purchase so the server can
  /// refuse a token bought by someone else. Throws [CheckoutCancelled] when the learner backs out or Play fails.
  Future<PlayPurchase> buy(String productId, {required String accountId});

  /// Purchases Play delivers outside [buy]: a pending payment that completed later, or one not yet checked
  /// because the app closed. The caller sends each to the server, which is safe to repeat.
  Stream<PlayPurchase> get delivered;

  /// Asks Play to deliver purchases not yet finished (they arrive on [delivered]).
  Future<void> resync();

  /// Tells Play the purchase is handled (after the server granted it).
  Future<void> finish(PlayPurchase purchase);
}

class InAppPurchasePlayBilling implements PlayBillingPort {
  InAppPurchasePlayBilling([InAppPurchase? iap])
    : _iap = iap ?? InAppPurchase.instance;

  final InAppPurchase _iap;

  static PlayPurchase _of(PurchaseDetails p) => PlayPurchase(
    productId: p.productID,
    purchaseToken: p.verificationData.serverVerificationData,
    pending: p.status == PurchaseStatus.pending,
    raw: p,
  );

  @override
  Stream<PlayPurchase> get delivered => _iap.purchaseStream
      .expand((list) => list)
      .where(
        (p) =>
            p.status == PurchaseStatus.purchased ||
            p.status == PurchaseStatus.restored,
      )
      .map(_of);

  @override
  Future<PlayPurchase> buy(
    String productId, {
    required String accountId,
  }) async {
    if (!await _iap.isAvailable()) {
      throw const CheckoutCancelled(
        'Google Play is not available on this phone right now. Check that the Play Store app is signed in, then try again.',
      );
    }
    final found = await _iap.queryProductDetails({productId});
    if (found.productDetails.isEmpty) {
      throw const CheckoutCancelled(
        'This item is not available on Google Play yet. Nothing was charged.',
      );
    }
    final done = Completer<PlayPurchase>();
    final sub = _iap.purchaseStream.listen(
      (list) {
        for (final p in list) {
          if (p.productID != productId || done.isCompleted) continue;
          switch (p.status) {
            case PurchaseStatus.purchased:
            case PurchaseStatus.restored:
            case PurchaseStatus.pending:
              done.complete(_of(p));
            case PurchaseStatus.canceled:
              done.completeError(const CheckoutCancelled());
            case PurchaseStatus.error:
              done.completeError(CheckoutCancelled(p.error?.message));
          }
        }
      },
      onError: (Object _) {
        if (!done.isCompleted) done.completeError(const CheckoutCancelled());
      },
    );
    try {
      // Consumed by the server after it grants, so passes and Sparks packs can be bought again. A purchase the
      // server never confirms is refunded by Google after 3 days.
      final started = await _iap.buyConsumable(
        purchaseParam: PurchaseParam(
          productDetails: found.productDetails.first,
          applicationUserName: accountId,
        ),
        autoConsume: false,
      );
      if (!started) throw const CheckoutCancelled();
      return await done.future;
    } finally {
      await sub.cancel();
    }
  }

  @override
  Future<void> resync() async {
    if (await _iap.isAvailable()) await _iap.restorePurchases();
  }

  @override
  Future<void> finish(PlayPurchase purchase) async {
    final raw = purchase.raw;
    if (raw is PurchaseDetails && raw.pendingCompletePurchase) {
      try {
        await _iap.completePurchase(raw);
      } on Object {
        // The server already consumed it, which also acknowledges it.
      }
    }
  }
}
