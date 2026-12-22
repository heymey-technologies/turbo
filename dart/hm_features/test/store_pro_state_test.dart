import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _autopay({
  String status = 'active',
  bool stopped = false,
}) => {
  'id': 'sub-1',
  'productId': 'pro_sub_1m',
  'title': 'Pro monthly, auto-renew',
  'status': status,
  'amountPaise': 12900,
  'currentPeriodEnd': '2026-12-30T06:00:00.000Z',
  'nextChargeAt': stopped ? null : '2026-12-30T06:00:00.000Z',
  'cancelAtCycleEnd': stopped,
  'canCancel': !stopped,
};

Map<String, dynamic> _free({List<Object> autopay = const []}) => {
  'plan': 'free',
  'proUntil': null,
  'sparks': 0,
  'purchases': <Object>[],
  'autopay': autopay,
};

Map<String, dynamic> _pro({bool stopped = false}) => {
  'plan': 'pro',
  'proUntil': '2026-12-30T06:00:00.000Z',
  'sparks': 0,
  'purchases': [
    {
      'id': 'p1',
      'productId': 'pro_sub_1m',
      'title': 'Pro monthly, auto-renew',
      'status': 'paid',
      'createdAt': '2026-11-30T06:00:00.000Z',
      'amountPaise': 12900,
      'paymentRef': 'pay_1',
    },
  ],
  'autopay': [_autopay(stopped: stopped)],
};

class _Api implements HmApi {
  /// What the server answers to GET /v1/me/subscription, in order; the last one repeats.
  _Api(this.answers);
  List<Map<String, dynamic>> answers;
  int reads = 0;
  final calls = <String>[];
  Object? verifyError;
  String verifyStatus = 'paid';
  Map<String, dynamic> Function()? afterVerify;

  @override
  Future<Map<String, dynamic>> mySubscription() async {
    final i = reads < answers.length ? reads : answers.length - 1;
    reads++;
    return answers[i];
  }

  @override
  Future<Map<String, dynamic>> myInvoices() async => {
    'items': [
      {'id': 'inv-1', 'purchaseId': 'p1'},
    ],
  };

  @override
  Future<Map<String, dynamic>> listProducts() async => {
    'items': [
      {
        'id': 'pro_sub_1m',
        'kind': 'pro_sub',
        'title': 'Pro monthly, auto-renew',
        'description': 'Everything in Pro.',
        'pricePaise': 12900,
        'days': 30,
        'recurring': true,
      },
    ],
    'priceNote': 'The price you see is what you pay.',
    'live': false,
  };

  @override
  Future<Map<String, dynamic>> createSubscription(String productId) async => {
    'id': 'sub-1',
    'subscriptionId': 'sub_rzp_1',
    'keyId': 'rzp_test_x',
    'name': 'HeyMey',
    'description': productId,
    'mandateTerms': 'Terms.',
  };

  @override
  Future<Map<String, dynamic>> verifySubscription(
    String id, {
    required String paymentId,
    required String signature,
  }) async {
    calls.add('verify:$id');
    final e = verifyError;
    if (e != null) throw e;
    final sub = afterVerify?.call() ?? _pro();
    answers = [sub];
    reads = 0;
    return {'status': verifyStatus, 'subscription': sub};
  }

  @override
  Future<Map<String, dynamic>> cancelSubscription(String id) async {
    calls.add('cancel:$id');
    answers = [_pro(stopped: true)];
    reads = 0;
    return _pro(stopped: true);
  }

  @override
  Future<String> invoiceUrl(String invoiceId) async =>
      'https://api.example.test/v1/invoices/doc/token123';

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Checkout implements CheckoutPort {
  _Checkout({this.dismiss = false});
  final bool dismiss;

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
    if (dismiss) throw const CheckoutCancelled('You closed the payment.');
    return CheckoutSuccess(
      paymentId: 'pay_1',
      signature: 'sig',
      subscriptionId: subscriptionId,
    );
  }
}

class _Opener implements LinkOpener {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  _Api api,
  Widget home, {
  CheckoutPort? checkout,
  LinkOpener? opener,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (_) async => null,
  );
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      hmApiProvider.overrideWithValue(api),
      if (checkout != null) checkoutProvider.overrideWithValue(checkout),
      if (opener != null) linkOpenerProvider.overrideWithValue(opener),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: HmTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return container;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('Pro is on', () {
    testWidgets(
      'shows plan, renewal date and amount, stop and receipts, and no buy button',
      (tester) async {
        final api = _Api([_pro()]);
        await _pump(tester, api, const StoreScreen());
        expect(find.text('You are Pro'), findsOneWidget);
        expect(find.text('Pro monthly, auto-renew'), findsWidgets);
        expect(find.text('Renews on 30 Dec 2026 for ₹129.'), findsOneWidget);
        expect(find.byKey(const Key('pro-continue')), findsNothing);
        expect(find.textContaining('Get Pro'), findsNothing);
        expect(find.byKey(const Key('pro-stop-sub-1')), findsOneWidget);
        expect(find.byKey(const Key('pro-open-receipts')), findsOneWidget);
      },
    );

    testWidgets(
      'stop auto-renew asks first, says Pro stays until the cycle end, then stops',
      (tester) async {
        final api = _Api([_pro()]);
        await _pump(tester, api, const StoreScreen());
        await tester.tap(find.byKey(const Key('pro-stop-sub-1')));
        await tester.pumpAndSettle();
        expect(
          api.calls,
          isEmpty,
          reason: 'nothing is sent before the confirm',
        );
        expect(
          find.textContaining('Pro stays on until 30 Dec 2026'),
          findsOneWidget,
        );
        // "Keep it" changes nothing.
        await tester.tap(find.byKey(const Key('stop-autopay-keep')));
        await tester.pumpAndSettle();
        expect(api.calls, isEmpty);
        await tester.tap(find.byKey(const Key('pro-stop-sub-1')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('stop-autopay-confirm')));
        await tester.pumpAndSettle();
        expect(api.calls, ['cancel:sub-1']);
        expect(
          find.text('Auto-renew is off. Pro stays on until 30 Dec 2026.'),
          findsOneWidget,
        );
        expect(find.byKey(const Key('pro-stop-sub-1')), findsNothing);
        expect(find.byKey(const Key('pro-continue')), findsNothing);
      },
    );

    testWidgets('Plan and receipts opens from the Pro screen', (tester) async {
      await _pump(tester, _Api([_pro()]), const StoreScreen());
      await tester.tap(find.byKey(const Key('pro-open-receipts')));
      await tester.pumpAndSettle();
      expect(find.text('Receipts'), findsWidgets);
      expect(find.byKey(const Key('restore-purchases')), findsOneWidget);
    });

    testWidgets(
      'a prepaid Pro user sees the end date and that it does not renew',
      (tester) async {
        final prepaid = _pro()..['autopay'] = <Object>[];
        await _pump(tester, _Api([prepaid]), const StoreScreen());
        expect(
          find.text(
            'Pro is on until 30 Dec 2026. It does not renew on its own.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('pro-continue')), findsNothing);
        expect(find.byKey(const Key('pro-stop-sub-1')), findsNothing);
      },
    );

    testWidgets('lays out at 200% text on a 320dp phone', (tester) async {
      tester.view.physicalSize = const Size(640, 1400);
      tester.view.devicePixelRatio = 2;
      await _pump(tester, _Api([_pro()]), const StoreScreen(), textScale: 2);
      tester.view.physicalSize = const Size(640, 1400);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('You are Pro'), findsOneWidget);
    });
  });

  group('paid, waiting for the server', () {
    testWidgets(
      'a mandate set up with Pro not on yet shows confirming, never the buy button',
      (tester) async {
        final api = _Api([
          _free(autopay: [_autopay(status: 'authenticated')]),
        ]);
        await _pump(tester, api, const StoreScreen());
        expect(find.text('Confirming your payment'), findsOneWidget);
        expect(find.byKey(const Key('pro-continue')), findsNothing);
        expect(find.textContaining('Get Pro'), findsNothing);
        expect(find.text('Not now'), findsNothing);
      },
    );

    testWidgets(
      'polls every 3 seconds and flips to Pro as soon as the server confirms',
      (tester) async {
        final api = _Api([
          _free(autopay: [_autopay(status: 'authenticated')]),
          _free(autopay: [_autopay(status: 'authenticated')]),
          _pro(),
        ]);
        await _pump(tester, api, const StoreScreen());
        final before = api.reads;
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 50));
        expect(api.reads, greaterThan(before));
        expect(find.text('Confirming your payment'), findsOneWidget);
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('You are Pro'), findsOneWidget);
        expect(find.text('Confirming your payment'), findsNothing);
        // The poll has stopped.
        final settled = api.reads;
        await tester.pump(const Duration(seconds: 30));
        expect(api.reads - settled, lessThanOrEqualTo(2));
      },
    );

    testWidgets(
      'gives up after 2 minutes with a calm note and a Check again button, still no buy button',
      (tester) async {
        final api = _Api([
          _free(autopay: [_autopay(status: 'authenticated')]),
        ]);
        await _pump(tester, api, const StoreScreen());
        for (var i = 0; i < 41; i++) {
          await tester.pump(const Duration(seconds: 3));
        }
        await tester.pump(const Duration(milliseconds: 50));
        expect(find.text('Still confirming your payment'), findsOneWidget);
        expect(find.byKey(const Key('pro-check-again')), findsOneWidget);
        expect(find.byKey(const Key('pro-continue')), findsNothing);
        final reads = api.reads;
        await tester.pump(const Duration(seconds: 30));
        expect(api.reads, reads, reason: 'polling stopped at the limit');
        await tester.tap(find.byKey(const Key('pro-check-again')));
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 50));
        expect(api.reads, greaterThan(reads));
      },
    );

    testWidgets('leaving the screen stops the polling', (tester) async {
      final api = _Api([
        _free(autopay: [_autopay(status: 'authenticated')]),
      ]);
      await _pump(tester, api, const StoreScreen());
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      final reads = api.reads;
      await tester.pump(const Duration(seconds: 30));
      expect(api.reads, reads);
    });

    testWidgets(
      'checkout paid but the server check cannot be reached: confirming, not the buy button',
      (tester) async {
        final api = _Api([_free()])..verifyError = HmApiException.network();
        await _pump(tester, api, const StoreScreen(), checkout: _Checkout());
        await tester.tap(find.byKey(const Key('pro-continue')));
        await _settle(tester);
        await tester.tap(find.byKey(const Key('mandate-agree')));
        await _settle(tester);
        expect(find.text('Payment received'), findsOneWidget);
        await tester.tap(find.text('Back to studying'));
        await _settle(tester);
        expect(find.text('Confirming your payment'), findsOneWidget);
        expect(find.byKey(const Key('pro-continue')), findsNothing);
      },
    );

    testWidgets(
      'the server says processing: confirming card, then Pro when it lands',
      (tester) async {
        final api = _Api([_free()])
          ..verifyStatus = 'processing'
          ..afterVerify = () => _free();
        await _pump(tester, api, const StoreScreen(), checkout: _Checkout());
        await tester.tap(find.byKey(const Key('pro-continue')));
        await _settle(tester);
        await tester.tap(find.byKey(const Key('mandate-agree')));
        await _settle(tester);
        await tester.tap(find.text('Back to studying'));
        await _settle(tester);
        expect(find.text('Confirming your payment'), findsOneWidget);
        api.answers = [_pro()];
        api.reads = 0;
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.text('You are Pro'), findsOneWidget);
      },
    );

    testWidgets('lays out at 200% text', (tester) async {
      final api = _Api([
        _free(autopay: [_autopay(status: 'authenticated')]),
      ]);
      await _pump(tester, api, const StoreScreen(), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text('Confirming your payment'), findsOneWidget);
    });
  });

  group('a dismissed checkout leaves nothing half-paid', () {
    testWidgets('closing Checkout verifies nothing and the buy button stays', (
      tester,
    ) async {
      final api = _Api([_free()]);
      await _pump(
        tester,
        api,
        const StoreScreen(),
        checkout: _Checkout(dismiss: true),
      );
      await tester.tap(find.byKey(const Key('pro-continue')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('mandate-agree')));
      await _settle(tester);
      expect(api.calls, isEmpty);
      expect(find.byKey(const Key('pro-continue')), findsOneWidget);
      expect(find.text('Confirming your payment'), findsNothing);
    });

    testWidgets('a refused signature is a failure, not a pending payment', (
      tester,
    ) async {
      final api = _Api([_free()])
        ..verifyError = const HmApiException(
          'PAYMENT_SIGNATURE_INVALID',
          'We could not verify this payment.',
        );
      await _pump(tester, api, const StoreScreen(), checkout: _Checkout());
      await tester.tap(find.byKey(const Key('pro-continue')));
      await _settle(tester);
      await tester.tap(find.byKey(const Key('mandate-agree')));
      await _settle(tester);
      expect(find.text('We could not verify this payment.'), findsOneWidget);
      expect(find.byKey(const Key('pro-continue')), findsOneWidget);
    });
  });

  group('Plan and receipts', () {
    testWidgets('View PDF opens the signed link asking for the PDF', (
      tester,
    ) async {
      final opener = _Opener();
      await _pump(
        tester,
        _Api([_pro()]),
        const ReceiptsScreen(),
        opener: opener,
      );
      await tester.tap(find.byKey(const Key('invoice-p1')));
      await _settle(tester);
      expect(opener.opened, [
        'https://api.example.test/v1/invoices/doc/token123?format=pdf',
      ]);
    });

    testWidgets('Restore purchases asks the server again and says so', (
      tester,
    ) async {
      final api = _Api([_pro()]);
      await _pump(tester, api, const ReceiptsScreen());
      final before = api.reads;
      await tester.ensureVisible(find.byKey(const Key('restore-purchases')));
      await tester.tap(find.byKey(const Key('restore-purchases')));
      await _settle(tester);
      expect(api.reads, greaterThan(before));
      expect(
        find.text('Checked. Your plan and receipts are up to date.'),
        findsOneWidget,
      );
    });
  });
}
