import 'dart:async';

import 'package:razorpay_flutter/razorpay_flutter.dart';

import 'checkout.dart';

/// Android (and iOS later): the official razorpay_flutter plugin.
class _NativeCheckout implements CheckoutPort {
  @override
  Future<CheckoutSuccess> pay({
    required String keyId,
    String? orderId,
    String? subscriptionId,
    int? amountPaise,
    required String name,
    required String description,
    String? email,
  }) {
    final done = Completer<CheckoutSuccess>();
    final rp = Razorpay();
    rp
      ..on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
        if (done.isCompleted) return;
        final id = r.paymentId;
        final sig = r.signature;
        if (id == null || sig == null) {
          done.completeError(const CheckoutCancelled());
        } else {
          done.complete(
            CheckoutSuccess(
              orderId: subscriptionId == null ? (r.orderId ?? orderId) : null,
              subscriptionId: subscriptionId,
              paymentId: id,
              signature: sig,
            ),
          );
        }
      })
      ..on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse r) {
        if (!done.isCompleted) {
          done.completeError(CheckoutCancelled(r.message));
        }
      })
      ..on(Razorpay.EVENT_EXTERNAL_WALLET, (_) {
        if (!done.isCompleted) done.completeError(const CheckoutCancelled());
      });
    rp.open({
      'key': keyId,
      'order_id': ?orderId,
      'subscription_id': ?subscriptionId,
      'amount': ?amountPaise,
      'currency': 'INR',
      'name': name,
      'description': description,
      'prefill': {'email': ?email},
      'theme': {'color': '#F2A33A'},
    });
    return done.future.whenComplete(rp.clear);
  }
}

CheckoutPort createCheckout() => _NativeCheckout();
