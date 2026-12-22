import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

// Test fixture only: prices shaped like the seeded catalogue, so layout and arithmetic can be checked.
Map<String, dynamic> _p(
  String id,
  String kind,
  int paise,
  int? days, {
  String? badge,
  int? sparks,
  bool recurring = false,
}) => {
  'id': id,
  'kind': kind,
  'title': id,
  'description': '',
  'pricePaise': paise,
  'days': days,
  'sparks': sparks,
  'badge': badge,
  'recurring': recurring,
};

final _full = [
  _p('pro_1m', 'pro', 14900, 30),
  _p('pro_3m', 'pro', 39900, 90),
  _p('pro_12m', 'pro', 99900, 365, badge: 'Best value'),
  _p('pro_sub_1m', 'pro_sub', 14900, 30, recurring: true),
  _p('pro_sub_3m', 'pro_sub', 39900, 90, recurring: true),
  _p(
    'pro_sub_12m',
    'pro_sub',
    99900,
    365,
    recurring: true,
    badge: 'Best value',
  ),
  _p('exam_pass', 'exam_pass', 49900, 365),
  _p('sparks_100', 'sparks', 2900, null, sparks: 100),
  _p('sparks_300', 'sparks', 7900, null, sparks: 300),
  _p('sparks_800', 'sparks', 19900, null, sparks: 800),
];

class _Api implements HmApi {
  _Api(this.items, {this.pro = false});
  final List<Map<String, dynamic>> items;
  final bool pro;
  final calls = <String>[];

  Map<String, dynamic> get _sub => {
    'plan': pro ? 'pro' : 'free',
    'proUntil': pro ? '2027-02-01T00:00:00.000Z' : null,
    'sparks': 40,
    'purchases': <Object>[],
    'autopay': <Object>[],
  };

  @override
  Future<Map<String, dynamic>> listProducts() async => {
    'items': items,
    'currency': 'INR',
    'priceNote': 'The price you see is what you pay.',
    'proFeatures': ['Unlimited practice and full mock tests', 'AI doubt help'],
    'live': false,
  };

  @override
  Future<Map<String, dynamic>> mySubscription() async => _sub;

  @override
  Future<Map<String, dynamic>> myInvoices() async => {'items': <Object>[]};

  @override
  Future<Map<String, dynamic>> createOrder(String productId) async {
    calls.add('order:$productId');
    return {
      'orderId': 'order_1',
      'productId': productId,
      'amountPaise': 1,
      'keyId': 'rzp_test_x',
      'name': 'HeyMey',
      'description': productId,
    };
  }

  @override
  Future<Map<String, dynamic>> verifyPayment(
    String orderId, {
    required String paymentId,
    required String signature,
  }) async {
    calls.add('verify:$orderId');
    return {'status': 'paid', 'subscription': _sub};
  }

  @override
  Future<Map<String, dynamic>> createSubscription(String productId) async {
    calls.add('subscription:$productId');
    return {
      'id': 'sub-1',
      'subscriptionId': 'sub_rzp_1',
      'keyId': 'rzp_test_x',
      'name': 'HeyMey',
      'description': productId,
      'mandateTerms': 'Terms for $productId.',
    };
  }

  @override
  Future<Map<String, dynamic>> verifySubscription(
    String id, {
    required String paymentId,
    required String signature,
  }) async {
    calls.add('verify-sub:$id');
    return {'status': 'paid', 'subscription': _sub};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Checkout implements CheckoutPort {
  _Checkout({this.dismiss = false});
  final bool dismiss;
  final opened = <String>[];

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
    opened.add(subscriptionId ?? orderId ?? '');
    if (dismiss) throw const CheckoutCancelled('Card declined by the bank.');
    return CheckoutSuccess(
      orderId: orderId,
      subscriptionId: subscriptionId,
      paymentId: 'pay_1',
      signature: 'sig',
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Api api, {
  _Checkout? checkout,
  Size size = const Size(412, 1800),
  double textScale = 1,
  bool calm = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (_) async => null,
  );
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        hmApiProvider.overrideWithValue(api),
        clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 1)),
        checkoutProvider.overrideWithValue(checkout ?? _Checkout()),
        proProgressProvider.overrideWith(
          (ref) async => const ProProgress(
            lampsLit: 4,
            lampsTotal: 120,
            focusSecondsThisMonth: 3600,
            studyDaysThisMonth: 3,
            mocksDone: 1,
            accountDays: 30,
          ),
        ),
      ],
      child: MaterialApp(
        theme: HmTheme.light(),
        builder: (context, child) => HmModes(
          calm: calm,
          lite: false,
          child: MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const StoreScreen()),
                ),
                child: const Text('open pro'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open pro'));
  await tester.pumpAndSettle();
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  group('plan model', () {
    final products = [for (final j in _full) ProductView.fromJson(j)];
    final plans = proPlans(products);

    test('groups prepaid and renewing products by length; Exam Pass last', () {
      expect(plans.map((p) => p.key), ['d30', 'd90', 'd365', 'exam_pass']);
      expect(plans[1].prepaid?.id, 'pro_3m');
      expect(plans[1].renewing?.id, 'pro_sub_3m');
      expect(plans.last.canRenew, isFalse);
      expect(plans.map((p) => p.title).take(3), [
        '1 month',
        '3 months',
        '12 months',
      ]);
    });

    test(
      'per-month hints come from the stored price, never from a list price',
      () {
        expect(plans[0].perMonth, isNull);
        expect(plans[1].perMonth, '₹133 a month');
        expect(plans[2].perMonth, '₹83 a month');
      },
    );

    test(
      'savings are the stored monthly price times the months, minus the plan price',
      () {
        expect(savingsPaise(plans[1], plans[0]), 14900 * 3 - 39900);
        expect(savingsPaise(plans[2], plans[0]), 14900 * 12 - 99900);
        expect(savingsPaise(plans[0], plans[0]), isNull);
        expect(savingsPaise(plans[2], null), isNull);
        final dearer = proPlans([
          ProductView.fromJson(_p('a', 'pro', 10000, 30)),
          ProductView.fromJson(_p('b', 'pro', 40000, 90)),
        ]);
        expect(savingsPaise(dearer[1], dearer[0]), isNull);
      },
    );

    test('a plan with one side picks it whatever the switch says', () {
      expect(plans.last.productFor(autoRenew: true).id, 'exam_pass');
      final only = proPlans([
        ProductView.fromJson(_p('s', 'pro_sub', 100, 30, recurring: true)),
      ]);
      expect(only.single.productFor(autoRenew: false).id, 's');
    });
  });

  testWidgets(
    'shows three plan cards with prices from the catalogue and the recommended one marked',
    (tester) async {
      await _pump(tester, _Api(_full));
      // The plans are a swipe: one card in the middle, the next peeking in.
      expect(find.byKey(const Key('plan-d30')), findsOneWidget);
      expect(find.byKey(const Key('plan-d90')), findsOneWidget);
      expect(find.byKey(const Key('price-d30')), findsOneWidget);
      expect(find.byKey(const Key('saving-d30')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('carousel-dot-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('carousel-dot-2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('plan-d365')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('price-d90'))).data,
        '₹399',
      );
      expect(find.text('₹83 a month'), findsOneWidget);
      expect(find.byKey(const Key('saving-d365')), findsOneWidget);
      // Best value is computed from the prices, so it marks the 12 month card only.
      expect(find.text('Best value'), findsOneWidget);
      expect(find.byKey(const Key('pro-not-now')), findsOneWidget);
    },
  );

  testWidgets(
    'one screen: starts on 1 month with auto-renew on, and the button pays through UPI Autopay',
    (tester) async {
      final api = _Api(_full);
      final checkout = _Checkout();
      await _pump(tester, api, checkout: checkout);
      expect(
        tester
            .widget<SwitchListTile>(find.byKey(const Key('autorenew-switch')))
            .value,
        isTrue,
      );
      expect(
        find.textContaining('It renews on 31 Dec 2026 for ₹149'),
        findsOneWidget,
      );
      expect(find.textContaining('Stop in one tap'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pro-continue')));
      await _settle(tester);
      expect(find.text('Terms for pro_sub_1m.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('mandate-agree')));
      await _settle(tester);
      expect(api.calls, ['subscription:pro_sub_1m', 'verify-sub:sub-1']);
      expect(checkout.opened, ['sub_rzp_1']);
    },
  );

  testWidgets(
    'turning auto-renew off buys the same length prepaid, once, with no mandate dialog',
    (tester) async {
      final api = _Api(_full);
      await _pump(tester, api);
      await tester.ensureVisible(find.byKey(const Key('carousel-dot-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('carousel-dot-1')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('autorenew-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('autorenew-switch')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('You pay ₹399 once for 90 days'),
        findsOneWidget,
      );
      expect(find.textContaining('nothing renews'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pro-continue')));
      await _settle(tester);
      expect(find.byKey(const Key('mandate-agree')), findsNothing);
      expect(api.calls, ['order:pro_3m', 'verify:order_1']);
    },
  );

  testWidgets(
    'a plan the server sells only prepaid keeps the switch off and disabled',
    (tester) async {
      final api = _Api([
        _p('pro_1m', 'pro', 14900, 30),
        _p('sparks_100', 'sparks', 2900, null, sparks: 100),
      ]);
      await _pump(tester, api);
      final sw = tester.widget<SwitchListTile>(
        find.byKey(const Key('autorenew-switch')),
      );
      expect(sw.value, isFalse);
      expect(sw.onChanged, isNull);
      expect(find.textContaining('Nothing renews'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pro-continue')));
      await _settle(tester);
      expect(api.calls.first, 'order:pro_1m');
    },
  );

  testWidgets(
    'someone who already has Pro sees You are Pro with the end date and no buy button',
    (tester) async {
      await _pump(tester, _Api(_full, pro: true));
      expect(find.text('You are Pro'), findsOneWidget);
      expect(find.textContaining('1 Feb 2027'), findsWidgets);
      expect(find.byKey(const Key('pro-continue')), findsNothing);
      expect(find.textContaining('Get Pro'), findsNothing);
      expect(find.textContaining('Extend Pro'), findsNothing);
    },
  );

  testWidgets('Not now closes the screen and charges nothing', (tester) async {
    final api = _Api(_full);
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('pro-not-now')));
    await tester.pumpAndSettle();
    expect(find.text('open pro'), findsOneWidget);
    expect(api.calls, isEmpty);
  });

  testWidgets(
    'a dismissed or failed Checkout is not a purchase: nothing is verified and the reason is shown',
    (tester) async {
      final api = _Api(_full);
      final checkout = _Checkout(dismiss: true);
      await _pump(tester, api, checkout: checkout);
      await tester.ensureVisible(find.byKey(const Key('autorenew-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('autorenew-switch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('pro-continue')));
      await _settle(tester);
      expect(checkout.opened, ['order_1']);
      expect(api.calls, ['order:pro_1m']);
      expect(find.textContaining('Card declined by the bank.'), findsOneWidget);
      expect(find.text('Pro is on'), findsNothing);
    },
  );

  testWidgets(
    'Sparks packs say cosmetic only, show server packs, and a tap buys one',
    (tester) async {
      final api = _Api(_full);
      await _pump(tester, api, size: const Size(412, 800));
      await tester.scrollUntilVisible(
        find.byKey(const Key('sparks-sparks_300')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sparks-copy')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('sparks-copy'))).data,
        startsWith('Cosmetic only.'),
      );
      expect(find.byKey(const Key('sparks-balance')), findsOneWidget);
      await tester.tap(find.byKey(const Key('sparks-sparks_300')));
      await _settle(tester);
      expect(api.calls.first, 'order:sparks_300');
    },
  );

  group('coin motion', () {
    testWidgets('spins in once, then stops (nothing keeps ticking)', (
      tester,
    ) async {
      await _pump(tester, _Api(_full));
      await tester.scrollUntilVisible(
        find.byKey(const Key('sparks-sparks_300')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('coin-spin')), findsWidgets);
      expect(find.byKey(const Key('coin-still')), findsNothing);
    });

    testWidgets('is still under Calm Mode', (tester) async {
      await _pump(tester, _Api(_full), calm: true);
      await tester.scrollUntilVisible(
        find.byKey(const Key('sparks-sparks_300')),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('coin-still')), findsWidgets);
      expect(find.byKey(const Key('coin-spin')), findsNothing);
    });
  });

  for (final (name, size, scale) in [
    ('320dp phone at 200% text', const Size(320, 640), 2.0),
    ('tablet', const Size(900, 1200), 1.0),
    ('phone at 100% text', const Size(360, 780), 1.0),
  ]) {
    testWidgets('lays out without overflow: $name', (tester) async {
      await _pump(tester, _Api(_full), size: size, textScale: scale);
      expect(tester.takeException(), isNull);
      final page = find.byType(Scrollable).first;
      for (
        var n = 0;
        n < 40 && find.byKey(const Key('sparks-sparks_300')).evaluate().isEmpty;
        n++
      ) {
        await tester.drag(page, const Offset(0, -300));
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      // The pinned button stays reachable.
      expect(find.byKey(const Key('pro-continue')), findsOneWidget);
    });
  }
}
