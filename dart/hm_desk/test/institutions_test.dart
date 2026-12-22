import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

const _id = '0193a000-0000-7000-8000-000000000201';
const _batchId = '0193a000-0000-7000-8000-000000000301';

final _detail = {
  'institution': {
    'id': _id,
    'name': 'Anna College',
    'type': 'college',
    'status': 'active',
    'contactName': 'Registrar',
    'contactEmail': 'reg@anna.test',
    'contactPhone': null,
    'batches': 1,
    'seatsTotal': 50,
    'seatsUsed': 2,
  },
  'batches': [
    {
      'id': _batchId,
      'name': 'Group 4 morning',
      'examCode': 'tnpsc-group-4',
      'examDate': null,
      'archived': false,
      'inviteCode': 'ABCD2345',
      'inviteExpiresAt': null,
      'learners': 2,
    },
  ],
  'seatPlans': [
    {
      'id': '0193a000-0000-7000-8000-000000000401',
      'seats': 50,
      'seatsUsed': 2,
      'startsAt': '2026-11-01T00:00:00.000Z',
      'endsAt': '2027-10-31T00:00:00.000Z',
      'pricePaise': 500000,
      'status': 'active',
      'paidVia': 'invoice',
      'paymentRef': 'INV-1',
    },
  ],
  'admins': [
    {
      'userId': '0193a000-0000-7000-8000-000000000501',
      'email': 'ia@anna.test',
      'grantedAt': '2026-11-01T00:00:00.000Z',
    },
  ],
};

Future<void> _pump(WidgetTester tester, {required bool isAdmin}) async {
  tester.view.physicalSize = const Size(1400, 2200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        deskInstitutionsProvider.overrideWith(
          (_) async => {
            'items': [
              {
                'id': _id,
                'name': 'Anna College',
                'type': 'college',
                'status': 'active',
                'contactName': 'Registrar',
                'contactEmail': 'reg@anna.test',
                'batches': 1,
                'seatsTotal': 50,
                'seatsUsed': 2,
              },
            ],
          },
        ),
        deskInstitutionProvider(_id).overrideWith((_) async => _detail),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(body: InstitutionsScreen(isAdmin: isAdmin)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test(
    'the Institutions section opens to ADMIN and INSTITUTION_ADMIN only',
    () {
      expect(DeskSection.institutions.openTo(['ADMIN']), isTrue);
      expect(DeskSection.institutions.openTo(['INSTITUTION_ADMIN']), isTrue);
      expect(DeskSection.institutions.openTo(['SUPPORT_AGENT']), isFalse);
      expect(DeskSection.institutions.openTo(['FINANCE', 'OPS']), isFalse);
    },
  );

  testWidgets(
    'an Admin sees the list with New institution, and the plan and admin controls inside',
    (tester) async {
      await _pump(tester, isAdmin: true);
      expect(find.byKey(const Key('inst-new')), findsOneWidget);
      await tester.tap(find.byKey(const Key('inst-$_id')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('plan-new')), findsOneWidget);
      expect(find.byKey(const Key('admin-add')), findsOneWidget);
      expect(find.byKey(const Key('inst-suspend')), findsOneWidget);
      expect(find.text('ABCD2345'), findsOneWidget);
    },
  );

  testWidgets(
    'an institution admin lands on their own institution with no plan, admin or status controls',
    (tester) async {
      await _pump(tester, isAdmin: false);
      expect(find.byKey(const Key('inst-new')), findsNothing);
      expect(find.byKey(const Key('batches-card')), findsOneWidget);
      expect(find.byKey(const Key('batch-new')), findsOneWidget);
      expect(find.byKey(const Key('plan-new')), findsNothing);
      expect(find.byKey(const Key('admin-add')), findsNothing);
      expect(find.byKey(const Key('inst-suspend')), findsNothing);
      expect(find.byKey(const Key('admins-card')), findsNothing);
    },
  );
}
