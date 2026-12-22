import 'dart:async';

import 'package:flutter/foundation.dart' show immutable;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';

import '../data/checkout.dart';
import '../data/play_billing.dart';
import '../../exam_hall/application/exam_hall_controller.dart'
    show mockListProvider;
import '../../plan/application/plan_controller.dart' show todayProvider;
import '../../practice/application/practice_providers.dart'
    show practiceUsageProvider;
import '../../profile/application/profile_controller.dart';
import '../../readiness/application/readiness_providers.dart'
    show readinessProvider;
import '../domain/store_models.dart';

final checkoutProvider = Provider<CheckoutPort>((ref) => createCheckout());

/// Google Play Billing, used only by the Play Store build.
final playBillingProvider = Provider<PlayBillingPort>(
  (ref) => InAppPurchasePlayBilling(),
);

final catalogueProvider = FutureProvider.autoDispose<StoreCatalogue>((
  ref,
) async {
  final json = await ref.watch(hmApiProvider).listProducts();
  return StoreCatalogue.fromJson(json);
});

final subscriptionProvider = FutureProvider<SubscriptionView>((ref) async {
  final json = await ref.watch(hmApiProvider).mySubscription();
  return SubscriptionView.fromJson(json);
});

/// Receipt id by purchase id, so each purchase can open its receipt.
final invoiceIdsProvider = FutureProvider<Map<String, String>>((ref) async {
  final json = await ref.watch(hmApiProvider).myInvoices();
  return {
    for (final i in (json['items'] as List? ?? const []))
      '${(i as Map)['purchaseId']}': '${i['id']}',
  };
});

/// Money changed what the learner may do, so everything that depends on Pro reloads at once: the plan, receipts, the
/// account, today's limits, the readiness meter and the mock lists.
void refreshEntitlements(Ref ref) {
  ref
    ..invalidate(subscriptionProvider)
    ..invalidate(invoiceIdsProvider)
    ..invalidate(meProvider)
    ..invalidate(catalogueProvider)
    ..invalidate(practiceUsageProvider)
    ..invalidate(readinessProvider)
    ..invalidate(todayProvider)
    ..invalidate(mockListProvider);
}

/// True when the signed-in user has Pro right now (server truth).
final isProProvider = Provider<bool>(
  (ref) => ref.watch(subscriptionProvider).value?.isPro ?? false,
);

/// What the learner picked on the Pro screen: a plan (null means the screen's default) and the auto-renew switch.
/// Auto-renew starts on; turning it off buys the same length prepaid, once.
@immutable
class PlanChoice {
  const PlanChoice({this.planKey, this.autoRenew = true});
  final String? planKey;
  final bool autoRenew;
}

class PlanChoiceController extends Notifier<PlanChoice> {
  @override
  PlanChoice build() => const PlanChoice();

  void pick(String planKey) =>
      state = PlanChoice(planKey: planKey, autoRenew: state.autoRenew);

  void setAutoRenew(bool on) =>
      state = PlanChoice(planKey: state.planKey, autoRenew: on);
}

final planChoiceProvider =
    NotifierProvider.autoDispose<PlanChoiceController, PlanChoice>(
      PlanChoiceController.new,
    );

/// Waiting for the server to confirm a Pro payment that Checkout already accepted.
@immutable
class ProConfirm {
  const ProConfirm({
    this.awaiting = false,
    this.polling = false,
    this.timedOut = false,
  });

  /// A payment was made on this phone and Pro is not on yet.
  final bool awaiting;
  final bool polling;

  /// Two minutes passed without confirmation; the learner can check again.
  final bool timedOut;

  ProConfirm copyWith({bool? awaiting, bool? polling, bool? timedOut}) =>
      ProConfirm(
        awaiting: awaiting ?? this.awaiting,
        polling: polling ?? this.polling,
        timedOut: timedOut ?? this.timedOut,
      );
}

/// Asks the server for the entitlement every 3 seconds for up to 2 minutes. The confirming card starts it and stops it
/// when the learner leaves the screen. Nothing is stored on the phone: after a restart the server's own subscription
/// (paid at checkout, Pro not on yet) brings the same card back.
class ProConfirmController extends Notifier<ProConfirm> {
  static const interval = Duration(seconds: 3);
  static const maxTicks = 40;

  Timer? _timer;
  int _ticks = 0;

  @override
  ProConfirm build() {
    ref.onDispose(() => _timer?.cancel());
    return const ProConfirm();
  }

  /// A purchase was paid and the server has not confirmed it yet.
  void markAwaiting() => state = state.copyWith(awaiting: true);

  void start() {
    if (_timer != null) return;
    _ticks = 0;
    state = state.copyWith(polling: true, timedOut: false);
    _timer = Timer.periodic(interval, (_) => unawaited(_tick()));
  }

  /// The learner left the screen. With no sign of a payment on the server, a stuck wait is dropped so they can buy.
  void stop() {
    _timer?.cancel();
    _timer = null;
    if (!ref.mounted) return;
    final seen = ref.read(subscriptionProvider).value?.paidPending ?? false;
    state = ProConfirm(awaiting: state.awaiting && !(state.timedOut && !seen));
  }

  Future<void> _tick() async {
    _ticks++;
    try {
      ref.invalidate(subscriptionProvider);
      final sub = await ref.read(subscriptionProvider.future);
      if (!ref.mounted) return;
      if (sub.isPro) {
        _timer?.cancel();
        _timer = null;
        state = const ProConfirm();
        refreshEntitlements(ref);
        return;
      }
    } on Object {
      // Offline or a slow server: try again on the next tick.
    }
    if (ref.mounted && _ticks >= maxTicks) {
      _timer?.cancel();
      _timer = null;
      state = state.copyWith(polling: false, timedOut: true);
    }
  }
}

final proConfirmProvider = NotifierProvider<ProConfirmController, ProConfirm>(
  ProConfirmController.new,
);

sealed class BuyOutcome {
  const BuyOutcome();
}

class BuyPaid extends BuyOutcome {
  const BuyPaid(this.subscription, {this.processing = false});
  final SubscriptionView subscription;

  /// The auto-renew mandate is set up; the first charge is confirmed by Razorpay shortly.
  final bool processing;
}

class BuyCancelled extends BuyOutcome {
  const BuyCancelled([this.message]);
  final String? message;
}

class BuyFailed extends BuyOutcome {
  const BuyFailed(this.message);
  final String message;
}

/// One purchase at a time: server order -> Razorpay Checkout -> server verifies the signature and grants.
class BuyController extends Notifier<String?> {
  /// The product id being bought, or null.
  @override
  String? build() {
    if (_playOn) {
      // Play purchases finished outside a buy (a slow payment that cleared later, or the app closed before the
      // server checked it) are sent to the server here. The server grants each purchase once, so repeats are safe.
      final play = ref.read(playBillingProvider);
      final sub = play.delivered.listen((p) => unawaited(_verifyPlay(p)));
      ref.onDispose(sub.cancel);
      unawaited(play.resync().catchError((Object _) {}));
    }
    return null;
  }

  bool get _playOn =>
      ref.read(distributionProvider) == Distribution.play &&
      ref.read(playBillingEnabledProvider);

  Future<void> _verifyPlay(PlayPurchase p) async {
    if (p.pending) return;
    try {
      final result = await ref
          .read(hmApiProvider)
          .verifyPlayPurchase(
            productId: p.productId,
            purchaseToken: p.purchaseToken,
          );
      if (result['status'] != 'pending') {
        await ref.read(playBillingProvider).finish(p);
      }
      if (ref.mounted) refreshEntitlements(ref);
    } on Object {
      // Left unfinished: Play delivers it again on the next resync.
    }
  }

  /// Play Store build: Google Play Billing for one-time products (docs/playstore/billing.md).
  Future<BuyOutcome> _buyOnPlay(ProductView product) async {
    if (!ref.read(playBillingEnabledProvider)) {
      return const BuyFailed(
        'Buying is not open in the Google Play version of HeyMey yet. '
        'Everything free keeps working.',
      );
    }
    if (product.recurring) {
      return const BuyFailed(
        'Auto-renew is not available in the Google Play version yet. '
        'Switch off auto-renew to buy the same time once.',
      );
    }
    final me = await ref.read(meProvider.future);
    final purchase = await ref
        .read(playBillingProvider)
        .buy(product.id, accountId: me.id);
    if (purchase.pending) {
      return const BuyCancelled(
        'Google Play is still confirming this payment. It is added to your '
        'account as soon as Play confirms it; there is nothing more to do.',
      );
    }
    final result = await ref
        .read(hmApiProvider)
        .verifyPlayPurchase(
          productId: product.id,
          purchaseToken: purchase.purchaseToken,
        );
    await ref.read(playBillingProvider).finish(purchase);
    refreshEntitlements(ref);
    return BuyPaid(
      SubscriptionView.fromJson(
        Map<String, dynamic>.from(result['subscription'] as Map),
      ),
      processing: result['status'] == 'pending',
    );
  }

  /// Runs the server check of a payment Checkout already accepted. If the check cannot be reached (offline, slow
  /// server), the money may be taken, so the screen waits and asks again instead of offering the buy button.
  Future<Map<String, dynamic>> _verified(
    Future<Map<String, dynamic>> Function() verify,
  ) async {
    try {
      return await verify();
    } on HmApiException catch (e) {
      // A refused signature is a real failure; anything else may be a payment still on its way.
      if (e.code == 'PAYMENT_SIGNATURE_INVALID' || e.code == 'NOT_FOUND') {
        rethrow;
      }
      return _unconfirmed();
    } on Object {
      return _unconfirmed();
    }
  }

  Map<String, dynamic> _unconfirmed() => {
    'status': 'processing',
    'subscription': const <String, dynamic>{'plan': 'free'},
  };

  /// [confirmMandate] shows the server's e-mandate terms before an auto-renewing plan opens Checkout; false stops.
  Future<BuyOutcome> buy(
    ProductView product, {
    Future<bool> Function(String terms)? confirmMandate,
  }) async {
    if (state != null) return const BuyCancelled();
    state = product.id;
    final api = ref.read(hmApiProvider);
    final checkout = ref.read(checkoutProvider);
    final onPlay = ref.read(distributionProvider) == Distribution.play;
    try {
      // The Play build never opens Razorpay: Play policy requires Play Billing for digital goods there.
      if (onPlay) return await _buyOnPlay(product);
      final Map<String, dynamic> result;
      if (product.recurring) {
        final sub = await api.createSubscription(product.id);
        final ok =
            confirmMandate == null ||
            await confirmMandate('${sub['mandateTerms']}');
        if (!ok) return const BuyCancelled();
        final success = await checkout.pay(
          keyId: '${sub['keyId']}',
          subscriptionId: '${sub['subscriptionId']}',
          name: '${sub['name']}',
          description: '${sub['description']}',
          email: sub['prefillEmail'] as String?,
        );
        result = await _verified(
          () => api.verifySubscription(
            '${sub['id']}',
            paymentId: success.paymentId,
            signature: success.signature,
          ),
        );
      } else {
        final order = await api.createOrder(product.id);
        final success = await checkout.pay(
          keyId: '${order['keyId']}',
          orderId: '${order['orderId']}',
          amountPaise: (order['amountPaise'] as num).toInt(),
          name: '${order['name']}',
          description: '${order['description']}',
          email: order['prefillEmail'] as String?,
        );
        result = await _verified(
          () => api.verifyPayment(
            success.orderId ?? '${order['orderId']}',
            paymentId: success.paymentId,
            signature: success.signature,
          ),
        );
      }
      final processing = result['status'] == 'processing';
      if (processing && product.isPro) {
        ref.read(proConfirmProvider.notifier).markAwaiting();
      }
      refreshEntitlements(ref);
      return BuyPaid(
        SubscriptionView.fromJson(
          Map<String, dynamic>.from(result['subscription'] as Map),
        ),
        processing: processing,
      );
    } on CheckoutCancelled catch (e) {
      return BuyCancelled(e.message);
    } on HmApiException catch (e) {
      return BuyFailed(e.message);
    } on TimeoutException {
      return const BuyFailed(
        'The payment took too long to confirm. If money was taken, it shows '
        'in Receipts within a few minutes, or it is refunded.',
      );
    } on Object catch (e) {
      if (!e.runtimeType.toString().contains('Socket') &&
          !e.runtimeType.toString().contains('ClientException')) {
        return const BuyFailed(
          'We could not finish this payment. If money was taken, it shows in '
          'Receipts within a few minutes, or it is refunded.',
        );
      }
      return const BuyFailed(
        'You look offline, so we could not confirm the payment. If money was '
        'taken, it shows in Receipts once you are back online, or it is '
        'refunded.',
      );
    } finally {
      if (ref.mounted) state = null;
    }
  }

  /// The learner's own refund (7-day rule). Returns an error message, or null when the money is on its way back.
  Future<String?> refund(String purchaseId) async {
    try {
      await ref.read(hmApiProvider).selfRefund(purchaseId);
      refreshEntitlements(ref);
      return null;
    } on HmApiException catch (e) {
      final reason = e.details['reason'];
      return reason is String && reason.isNotEmpty
          ? reason
          : e.code == 'REFUND_FAILED'
          ? 'The refund did not go through and nothing changed. Please try again in a few minutes.'
          : e.message;
    } on Object {
      return 'Could not ask for the refund. Please try again.';
    }
  }

  /// One tap: no further charges. The time already paid for stays. Returns an error message, or null.
  Future<String?> stopAutoRenew(String id) async {
    try {
      await ref.read(hmApiProvider).cancelSubscription(id);
      refreshEntitlements(ref);
      return null;
    } on HmApiException catch (e) {
      return e.message;
    } on Object {
      return 'Could not stop auto-renew. Please try again.';
    }
  }

  /// Restore purchases. Pro belongs to the account on the server, so this asks the server again (and, in the Play build,
  /// asks Google Play for purchases it has not delivered). Returns an error message, or null.
  Future<String?> restore() async {
    try {
      if (_playOn) await ref.read(playBillingProvider).resync();
      refreshEntitlements(ref);
      await ref.read(subscriptionProvider.future);
      return null;
    } on HmApiException catch (e) {
      return e.message;
    } on Object {
      return 'Could not check your purchases. Please try again.';
    }
  }
}

final buyControllerProvider = NotifierProvider<BuyController, String?>(
  BuyController.new,
);
