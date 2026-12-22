import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  List<Override> overrides, {
  double scale = 1,
  Size size = const Size(1200, 1400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides,
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: HmTheme.dark(),
          home: Scaffold(body: screen),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _challenge = {
  'id': '019a0000-0000-7000-8000-000000000e02',
  'slug': 'spring-fest',
  'name': 'Spring Fest Challenge',
  'venueTag': 'spring-fest',
  'setName': 'expo-challenge-spring-fest',
  'startsAt': '2027-01-10T04:00:00Z',
  'endsAt': '2027-01-12T16:00:00Z',
  'passPercent': 60,
  'questionCount': 10,
  'timeLimitSeconds': 200,
  'blockScreenshots': true,
  'maxLeaves': 1,
  'codePrefix': 'SPR',
  'status': 'draft',
  'phase': 'draft',
  'activeQuestions': 12,
  'started': 0,
  'submitted': 0,
  'passed': 0,
  'codesIssued': 0,
  'codesRedeemed': 0,
};

void main() {
  for (final scale in [1.0, 2.0]) {
    final tag = scale == 1 ? '100' : '200';
    testWidgets('Challenges: list and golden at $tag% text', (tester) async {
      await _pump(tester, const ChallengesScreen(), [
        deskChallengesProvider.overrideWith(
          (_) async => {
            'items': [_challenge],
          },
        ),
      ], scale: scale);
      expect(find.text('Spring Fest Challenge'), findsOneWidget);
      expect(find.byKey(const Key('publish-spring-fest')), findsOneWidget);
      expect(find.textContaining('SPR-'), findsWidgets);
      await expectLater(
        find.byType(ChallengesScreen),
        matchesGoldenFile('goldens/challenges_$tag.png'),
      );
    });

    testWidgets('Finance: payments and golden at $tag% text', (tester) async {
      await _pump(tester, const FinanceScreen(), [
        hmApiProvider.overrideWithValue(_FakeApi()),
        financeRevenueProvider.overrideWith(
          (_) async => <String, dynamic>{'lines': <Object>[]},
        ),
      ], scale: scale);
      expect(find.text('Pro, 1 month'), findsOneWidget);
      expect(
        find.byKey(const Key('finance-view-reconciliation')),
        findsOneWidget,
      );
      await expectLater(
        find.byType(FinanceScreen),
        matchesGoldenFile('goldens/finance_$tag.png'),
      );
    });

    testWidgets('Roles: matrix and golden at $tag% text', (tester) async {
      await _pump(tester, const RolesScreen(), [
        roleMatrixProvider.overrideWith(
          (_) async => {
            'permissions': [
              {
                'key': 'ops.alerts',
                'label': 'Approve Exam Alerts',
                'group': 'Operations',
              },
              {
                'key': 'finance.view',
                'label': 'See payments',
                'group': 'Finance',
              },
            ],
            'roles': [
              {
                'role': 'OPS',
                'permissions': ['ops.alerts'],
              },
              {
                'role': 'ADMIN',
                'permissions': ['ops.alerts', 'finance.view'],
              },
            ],
          },
        ),
      ], scale: scale);
      expect(find.byKey(const Key('perm-ops.alerts')), findsOneWidget);
      await tester.tap(find.byKey(const Key('perm-finance.view')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('roles-save')), findsOneWidget);
      await tester.tap(find.byKey(const Key('role-ADMIN')));
      await tester.pumpAndSettle();
      expect(
        find.text('Admin holds every permission and cannot be edited.'),
        findsOneWidget,
      );
      await expectLater(
        find.byType(RolesScreen),
        matchesGoldenFile('goldens/roles_$tag.png'),
      );
    });
  }

  testWidgets('Finance: a 403 says the role does not include it', (
    tester,
  ) async {
    await _pump(tester, const FinanceScreen(), [
      hmApiProvider.overrideWithValue(_DeniedApi()),
    ]);
    expect(
      find.textContaining('Your role does not include this'),
      findsWidgets,
    );
  });

  testWidgets('Finance: mobile width has no overflow', (tester) async {
    await _pump(tester, const FinanceScreen(), [
      hmApiProvider.overrideWithValue(_FakeApi()),
    ], size: const Size(390, 900));
    expect(tester.takeException(), isNull);
  });
}

class _FakeApi implements HmApi {
  @override
  Future<Map<String, dynamic>> financePayments({
    String? status,
    String? plan,
    String? from,
    String? to,
    String? before,
    int limit = 25,
  }) async => {
    'items': [
      {
        'id': '019a0000-0000-7000-8000-0000000000a1',
        'productTitle': 'Pro, 1 month',
        'email': 'learner@example.com',
        'amountPaise': 11800,
        'status': 'paid',
        'createdAt': '2026-12-01T05:00:00Z',
      },
    ],
    'nextBefore': null,
  };

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _DeniedApi implements HmApi {
  @override
  Future<Map<String, dynamic>> financePayments({
    String? status,
    String? plan,
    String? from,
    String? to,
    String? before,
    int limit = 25,
  }) async =>
      throw const HmApiException('FORBIDDEN', 'Not allowed', statusCode: 403);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
