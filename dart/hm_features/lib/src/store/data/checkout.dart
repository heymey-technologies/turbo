import 'checkout_stub.dart'
    if (dart.library.js_interop) 'checkout_web.dart'
    if (dart.library.io) 'checkout_native.dart'
    as impl;

/// What Razorpay Checkout returns after a successful payment. The server checks the signature before granting.
class CheckoutSuccess {
  const CheckoutSuccess({
    this.orderId,
    required this.paymentId,
    required this.signature,
    this.subscriptionId,
  });

  /// Set for a one-time order.
  final String? orderId;

  /// Set for an auto-renewing plan (Razorpay subscription). The server checks payment_id|subscription_id.
  final String? subscriptionId;
  final String paymentId;
  final String signature;
}

/// The person closed Checkout or the payment failed. Nothing was granted; money is never taken without a grant
/// (Razorpay refunds an authorised payment that is never captured).
class CheckoutCancelled implements Exception {
  const CheckoutCancelled([this.message]);
  final String? message;
}

/// Opens Razorpay Checkout for one server-created order, or for a server-created subscription (UPI Autopay or card
/// mandate). Exactly one of [orderId] and [subscriptionId] is given.
abstract interface class CheckoutPort {
  Future<CheckoutSuccess> pay({
    required String keyId,
    String? orderId,
    String? subscriptionId,
    int? amountPaise,
    required String name,
    required String description,
    String? email,
  });
}

CheckoutPort createCheckout() => impl.createCheckout();
