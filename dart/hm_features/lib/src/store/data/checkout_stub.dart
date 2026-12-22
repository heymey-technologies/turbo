import 'checkout.dart';

class _Unsupported implements CheckoutPort {
  @override
  Future<CheckoutSuccess> pay({
    required String keyId,
    String? orderId,
    String? subscriptionId,
    int? amountPaise,
    required String name,
    required String description,
    String? email,
  }) => Future.error(
    const CheckoutCancelled('Payments are not available on this device.'),
  );
}

CheckoutPort createCheckout() => _Unsupported();
