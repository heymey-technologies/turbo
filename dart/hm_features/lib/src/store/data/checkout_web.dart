import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'checkout.dart';

const _script = 'https://checkout.razorpay.com/v1/checkout.js';

Future<void> _loadScript() async {
  if (globalContext.has('Razorpay')) return;
  final done = Completer<void>();
  final tag = web.HTMLScriptElement()
    ..src = _script
    ..async = true;
  tag
    ..onload = ((web.Event _) => done.complete()).toJS
    ..onerror = ((web.Event _) => done.completeError(
      const CheckoutCancelled(
        'Could not load Razorpay. Check your connection.',
      ),
    )).toJS;
  web.document.head!.append(tag);
  await done.future;
}

/// Web app: Razorpay's checkout.js, loaded on first use only.
class _WebCheckout implements CheckoutPort {
  @override
  Future<CheckoutSuccess> pay({
    required String keyId,
    String? orderId,
    String? subscriptionId,
    int? amountPaise,
    required String name,
    required String description,
    String? email,
  }) async {
    await _loadScript();
    final done = Completer<CheckoutSuccess>();
    // Razorpay keeps the modal open after a failed attempt so the learner can retry. If they then close it, say why.
    String? lastFailure;
    final options =
        <String, Object?>{
              'key': keyId,
              'order_id': ?orderId,
              'subscription_id': ?subscriptionId,
              'amount': ?amountPaise,
              'currency': 'INR',
              'name': name,
              'description': description,
              'prefill': {'email': ?email},
              'theme': {'color': '#F2A33A'},
            }.jsify()!
            as JSObject;
    options
      ..setProperty(
        'handler'.toJS,
        ((JSObject r) {
          final id = r.getProperty<JSString?>('razorpay_payment_id'.toJS);
          final sig = r.getProperty<JSString?>('razorpay_signature'.toJS);
          final order = r.getProperty<JSString?>('razorpay_order_id'.toJS);
          if (done.isCompleted) return;
          if (id == null || sig == null) {
            done.completeError(const CheckoutCancelled());
          } else {
            done.complete(
              CheckoutSuccess(
                orderId: subscriptionId == null
                    ? (order?.toDart ?? orderId)
                    : null,
                subscriptionId: subscriptionId,
                paymentId: id.toDart,
                signature: sig.toDart,
              ),
            );
          }
        }).toJS,
      )
      ..setProperty(
        'modal'.toJS,
        <String, Object?>{}.jsify()! as JSObject..setProperty(
          'ondismiss'.toJS,
          (() {
            if (!done.isCompleted) {
              done.completeError(CheckoutCancelled(lastFailure));
            }
          }).toJS,
        ),
      );
    final ctor = globalContext.getProperty<JSFunction>('Razorpay'.toJS);
    final rp = ctor.callAsConstructor<JSObject>(options);
    rp.callMethod<JSAny?>(
      'on'.toJS,
      'payment.failed'.toJS,
      ((JSObject r) {
        final error = r.getProperty<JSObject?>('error'.toJS);
        lastFailure = error?.getProperty<JSString?>('description'.toJS)?.toDart;
      }).toJS,
    );
    rp.callMethod<JSAny?>('open'.toJS);
    return done.future;
  }
}

CheckoutPort createCheckout() => _WebCheckout();
