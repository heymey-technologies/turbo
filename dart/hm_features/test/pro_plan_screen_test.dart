import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

// Test fixture only: a catalogue with a Rs 129 month, a 3-month and a 12-month plan, in the shape the API sends.
Map<String, dynamic> _p(String id, String kind, int paise, int days) => {
  'id': id,
  'kind': kind,
  'title': id,
  'description': '',
  'pricePaise': paise,
  'days': days,
  'recurring': kind == 'pro_sub',
};

class _Api implements HmApi {
  final bought = <String>[];

  @override
  Future<Map<String, dynamic>> listProducts() async => {
    'items': [
      _p('pro_1m', 'pro', 12900, 30),
      _p('pro_3m', 'pro', 29900, 90),
      _p('pro_12m', 'pro', 99900, 365),
    ],
    'currency': 'INR',
    'priceNote': 'The price you see is what you pay.',
    'proFeatures': ['Unlimited practice and full mock tests'],
    'live': false,
  };

  @override
  Future<Map<String, dynamic>> mySubscription() async => {
    'plan': 'free',
    'proUntil': null,
    'sparks': 0,
    'purchases': <Object>[],
    'autopay': <Object>[],
  };

  @override
  Future<Map<String, dynamic>> myInvoices() async => {'items': <Object>[]};

  @override
  Future<Map<String, dynamic>> createOrder(String productId) async {
    bought.add(productId);
    throw const CheckoutCancelled('Stopped in the test.');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'plan screen shows the biryani value line and the downsell with real prices at ${(scale * 100).round()}% text',
      (t) async {
        t.view.physicalSize = const Size(412, 2400);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (_) async => null,
        );
        final api = _Api();
        final h = Harness(
          profile: FakeProfileRepository()
            ..user = MeInfo(
              id: 'u-1',
              email: 'priya@example.com',
              calmMode: false,
              roles: const ['ASPIRANT'],
              isMinor: false,
              createdAt: fixedNow.subtract(const Duration(days: 20)),
            ),
          extra: [
            hmApiProvider.overrideWithValue(api),
            proNudgesEnabledProvider.overrideWith((ref) async => true),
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
        );
        await t.pumpWidget(
          h.app(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const StoreScreen(),
            ),
          ),
        );
        await t.pumpAndSettle();

        expect(find.byKey(const Key('pro-value-line')), findsOneWidget);
        expect(
          find.textContaining('All Pro features for ₹129 a month.'),
          findsOneWidget,
        );
        expect(find.textContaining('single chicken biryani'), findsOneWidget);

        await t.ensureVisible(find.byKey(const Key('pro-continue')));
        await t.tap(find.byKey(const Key('pro-continue')));
        await t.pumpAndSettle();
        expect(find.text('Before you pay'), findsOneWidget);
        expect(
          find.text('The 3-month plan costs ₹100 a month. You save ₹88.'),
          findsOneWidget,
        );
        expect(api.bought, isEmpty, reason: 'the sheet never charges');
        expect(t.takeException(), isNull);
      },
    );
  }
}
