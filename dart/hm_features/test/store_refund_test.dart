import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

Map<String, dynamic> _purchase({
  required String id,
  required String productId,
  required String status,
  Map<String, dynamic>? refund,
}) => {
  'id': id,
  'productId': productId,
  'title': productId == 'pro_1m' ? 'Pro for 1 month' : '100 Sparks',
  'amountPaise': productId == 'pro_1m' ? 12900 : 2900,
  'status': status,
  'createdAt': '2026-11-30T06:00:00.000Z',
  'paidAt': '2026-11-30T06:00:00.000Z',
  'paymentRef': 'pay_$id',
  'refund': refund,
};

class _Api implements HmApi {
  _Api({this.fail});

  final HmApiException? fail;
  final calls = <String>[];
  bool refunded = false;

  @override
  Future<Map<String, dynamic>> mySubscription() async => {
    'plan': refunded ? 'free' : 'pro',
    'proUntil': refunded ? null : '2026-12-30T06:00:00.000Z',
    'addonUntil': null,
    'sparks': 0,
    'autopay': <Object>[],
    'preDebitNotice': '',
    'purchases': [
      _purchase(
        id: 'p1',
        productId: 'pro_1m',
        status: refunded ? 'refunded' : 'paid',
        refund: refunded
            ? null
            : {
                'eligible': true,
                'until': '2026-12-07T06:00:00.000Z',
                'reason': null,
              },
      ),
      _purchase(
        id: 'p2',
        productId: 'sparks_100',
        status: 'paid',
        refund: {
          'eligible': false,
          'until': '2026-12-07T06:00:00.000Z',
          'reason':
              'Sparks from this pack have been spent, so it cannot be refunded.',
        },
      ),
    ],
  };

  @override
  Future<Map<String, dynamic>> myInvoices() async => {'items': <Object>[]};

  @override
  Future<Map<String, dynamic>> selfRefund(String purchaseId) async {
    calls.add('refund:$purchaseId');
    if (fail != null) throw fail!;
    refunded = true;
    return {
      'status': 'refunded',
      'amountPaise': 12900,
      'subscription': await mySubscription(),
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, _Api api) async {
  tester.view.physicalSize = const Size(1080, 3000);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MaterialApp(theme: HmTheme.light(), home: const ReceiptsScreen()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'an eligible purchase offers a refund that runs only after a confirmed tap',
    (tester) async {
      final api = _Api();
      await _pump(tester, api);
      expect(
        find.text('You can get a full refund until 7 Dec 2026.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Sparks from this pack have been spent, so it cannot be refunded.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('refund-button-p2')), findsNothing);
      expect(find.byKey(const Key('refund-rule')), findsOneWidget);

      await tester.tap(find.byKey(const Key('refund-button-p1')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pro ends now'), findsOneWidget);
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      expect(api.calls, isEmpty);

      await tester.tap(find.byKey(const Key('refund-button-p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('refund-confirm')));
      await tester.pumpAndSettle();
      expect(api.calls, ['refund:p1']);
      expect(
        find.text('Refund started. You get a refund receipt by email.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('refund-button-p1')), findsNothing);
      expect(find.text('Free plan'), findsOneWidget);
    },
  );

  testWidgets('a refused refund shows the server reason in plain words', (
    tester,
  ) async {
    final api = _Api(
      fail: const HmApiException(
        'REFUND_NOT_ALLOWED',
        'This payment cannot be refunded that way.',
        statusCode: 409,
        details: {
          'reason':
              'You have started 3 full mock tests since buying Pro, so this purchase cannot be refunded.',
        },
      ),
    );
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('refund-button-p1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('refund-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'You have started 3 full mock tests since buying Pro, so this purchase cannot be refunded.',
      ),
      findsOneWidget,
    );
  });
}
