import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

Future<void> pump(WidgetTester tester, Harness h, Widget screen) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(h.app(screen));
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  group('approve a request', () {
    testWidgets(
      'nothing is pre-ticked: approve stays off until the code and the confirmation are given',
      (tester) async {
        final h = Harness();
        await pump(tester, h, const ApproveRequestScreen());
        expect(find.text('What we collect'), findsOneWidget);
        expect(find.text('• Show ads'), findsOneWidget);

        final approve = find.byKey(const Key('guardian-approve'));
        expect(tester.widget<HmPrimaryButton>(approve).onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('guardian-code')),
          'ABCDEF-GHJKMN',
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<HmPrimaryButton>(approve).onPressed,
          isNull,
          reason: 'still needs the confirmation',
        );

        await tap(tester, 'guardian-confirm');
        expect(tester.widget<HmPrimaryButton>(approve).onPressed, isNotNull);
      },
    );

    testWidgets(
      'approving sends the code and the notice version, then says what happens next',
      (tester) async {
        final h = Harness();
        await pump(tester, h, const ApproveRequestScreen());
        await tester.enterText(
          find.byKey(const Key('guardian-code')),
          'ABCDEF-GHJKMN',
        );
        await tap(tester, 'guardian-confirm');
        await tap(tester, 'guardian-approve');
        expect(h.guardian.approvedCode, 'ABCDEF-GHJKMN');
        expect(h.guardian.calls, contains('approve:g-test'));
        expect(find.byKey(const Key('guardian-approved')), findsOneWidget);
      },
    );

    testWidgets('a wrong code shows the server message and stays on the form', (
      tester,
    ) async {
      final h = Harness(
        guardian: FakeGuardianRepository(
          approveError: const HmApiException(
            'GUARDIAN_CODE_INVALID',
            'That approval code is not right, or it is for a different email address. Please check the email and try again.',
            statusCode: 422,
          ),
        ),
      );
      await pump(tester, h, const ApproveRequestScreen());
      await tester.enterText(
        find.byKey(const Key('guardian-code')),
        'ABCDEF-GHJKMN',
      );
      await tap(tester, 'guardian-confirm');
      await tap(tester, 'guardian-approve');
      expect(find.byKey(const Key('guardian-error')), findsOneWidget);
      expect(find.byKey(const Key('guardian-approved')), findsNothing);
    });

    testWidgets('declining asks the server to erase the request', (
      tester,
    ) async {
      final h = Harness();
      await pump(tester, h, const ApproveRequestScreen());
      await tester.enterText(
        find.byKey(const Key('guardian-code')),
        'ABCDEF-GHJKMN',
      );
      await tester.pumpAndSettle();
      await tap(tester, 'guardian-decline');
      expect(h.guardian.calls, contains('decline'));
    });
  });

  group('my child', () {
    testWidgets(
      'shows study time, lamps and last active, and says messages are never shown',
      (tester) async {
        final h = Harness();
        await pump(
          tester,
          h,
          const ChildDashboardScreen(
            childId: 'c1',
            guardianEmail: 'p@example.com',
          ),
        );
        expect(find.text('Ravi'), findsOneWidget);
        expect(find.text('2 h 15 min of focused study'), findsOneWidget);
        expect(find.text('4 of 12 lamps lit'), findsOneWidget);
        expect(find.text('Last active: Not yet'), findsOneWidget);
        expect(find.textContaining('never see messages'), findsOneWidget);
      },
    );

    testWidgets('pause then resume', (tester) async {
      final h = Harness();
      await pump(
        tester,
        h,
        const ChildDashboardScreen(
          childId: 'c1',
          guardianEmail: 'p@example.com',
        ),
      );
      expect(find.text('Pause account'), findsOneWidget);
      await tap(tester, 'guardian-pause-toggle');
      expect(h.guardian.calls, contains('pause'));
      expect(find.text('Resume account'), findsOneWidget);
      await tap(tester, 'guardian-pause-toggle');
      expect(h.guardian.calls, contains('resume'));
    });

    testWidgets(
      'withdrawing consent needs an emailed code and a 6-digit entry',
      (tester) async {
        final h = Harness();
        await pump(
          tester,
          h,
          const WithdrawConsentScreen(
            childId: 'c1',
            guardianEmail: 'p@example.com',
          ),
        );
        expect(find.textContaining('after 7 days'), findsOneWidget);
        expect(find.byKey(const Key('guardian-delete-confirm')), findsNothing);
        await tap(tester, 'guardian-send-code');
        expect(h.guardian.calls, contains('requestActionCode:p@example.com'));
        final confirm = find.byKey(const Key('guardian-delete-confirm'));
        expect(tester.widget<HmPrimaryButton>(confirm).onPressed, isNull);
        await tester.enterText(
          find.byKey(const Key('guardian-delete-code')),
          '123456',
        );
        await tester.pumpAndSettle();
        await tap(tester, 'guardian-delete-confirm');
        expect(h.guardian.deletedCode, '123456');
      },
    );
  });

  group('home', () {
    testWidgets('lists approved children and opens the approve screen', (
      tester,
    ) async {
      final h = Harness();
      await pump(tester, h, const GuardianHomeScreen(email: 'p@example.com'));
      expect(find.text('Ravi'), findsOneWidget);
      expect(find.text('Active until their 18th birthday'), findsOneWidget);
      await tap(tester, 'guardian-approve-open');
      expect(find.byKey(const Key('guardian-code')), findsOneWidget);
    });
  });
}
