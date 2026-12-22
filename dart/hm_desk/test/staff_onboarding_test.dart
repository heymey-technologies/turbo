import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:hm_core/hm_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

const _uid = '0193a000-0000-7000-8000-000000000901';

const _selfId = '0193a000-0000-7000-8000-000000000777';

Map<String, dynamic> _found({
  bool canHold = true,
  List<String> roles = const [],
}) => {
  'found': true,
  'userId': '0193a000-0000-7000-8000-000000000555',
  'email': 'new@heymey.app',
  'roles': roles,
  'canHoldStaffRole': canHold,
};

StaffLookupFn _lookup(Map<String, dynamic> r, [List<String>? log]) =>
    (email) async {
      log?.add(email);
      return r;
    };

Future<void> _pump(
  WidgetTester tester, {
  List<Override> overrides = const [],
  String? viewer,
}) async {
  tester.view.physicalSize = const Size(1400, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        ...overrides,
        deskViewerIdProvider.overrideWithValue(viewer),
        staffListProvider.overrideWith(
          (_) async => [
            {
              'userId': _uid,
              'email': 'asha@heymey.app',
              'roles': [
                {'role': 'REVIEWER', 'grantedAt': '2026-12-01T00:00:00.000Z'},
              ],
              'disabled': false,
            },
          ],
        ),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: const Scaffold(body: StaffScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'the team shows plain role chips, the sign-up hint and the matrix link',
    (tester) async {
      await _pump(tester);
      expect(find.text('Reviewer'), findsWidgets);
      expect(find.byKey(const Key('staff-hint')), findsOneWidget);
      expect(find.textContaining('authenticator app (TOTP)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('staff-matrix')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('role-matrix')), findsOneWidget);
      expect(find.text('Who can do what'), findsWidgets);
    },
  );

  Future<void> openAdd(WidgetTester tester, String email) async {
    await tester.tap(find.byKey(const Key('staff-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('staff-email')), email);
    await tester.tap(find.byKey(const Key('staff-lookup')));
    await tester.pumpAndSettle();
  }

  FilledButton add(WidgetTester tester) =>
      tester.widget(find.byKey(const Key('staff-add-confirm')));

  testWidgets('no account yet: says so and keeps Add off', (tester) async {
    await _pump(
      tester,
      overrides: [
        staffLookupProvider.overrideWithValue(
          _lookup({
            'found': false,
            'userId': null,
            'email': 'x@y.com',
            'roles': <String>[],
            'canHoldStaffRole': false,
          }),
        ),
      ],
    );
    await openAdd(tester, 'x@y.com');
    expect(
      find.text(
        'No account with this email yet. Ask them to sign up in the app first.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('staff-preset-REVIEWER')));
    await tester.pumpAndSettle();
    expect(add(tester).onPressed, isNull);
  });

  testWidgets('an under-18 account cannot hold a staff role', (tester) async {
    await _pump(
      tester,
      overrides: [
        staffLookupProvider.overrideWithValue(_lookup(_found(canHold: false))),
      ],
    );
    await openAdd(tester, 'new@heymey.app');
    expect(
      find.text('Under-18 accounts cannot hold staff roles'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('staff-preset-REVIEWER')));
    await tester.pumpAndSettle();
    expect(add(tester).onPressed, isNull);
  });

  testWidgets('a found account shows current roles; Finance preset works', (
    tester,
  ) async {
    final log = <String>[];
    await _pump(
      tester,
      overrides: [
        staffLookupProvider.overrideWithValue(
          _lookup(_found(roles: ['ASPIRANT', 'REVIEWER']), log),
        ),
      ],
    );
    await openAdd(tester, ' New@HeyMey.app ');
    expect(log, ['new@heymey.app']);
    expect(find.byKey(const Key('staff-current-roles')), findsOneWidget);
    expect(find.textContaining('Reviewer'), findsWidgets);
    expect(add(tester).onPressed, isNull);
    await tester.tap(find.byKey(const Key('staff-preset-FINANCE')));
    await tester.pumpAndSettle();
    expect(add(tester).onPressed, isNotNull);
  });

  testWidgets('granting Admin needs a tick and a reason of 10 characters', (
    tester,
  ) async {
    await _pump(
      tester,
      overrides: [staffLookupProvider.overrideWithValue(_lookup(_found()))],
    );
    await openAdd(tester, 'new@heymey.app');
    await tester.ensureVisible(find.byKey(const Key('staff-role-ADMIN')));
    await tester.tap(find.byKey(const Key('staff-role-ADMIN')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('staff-admin-warning')), findsOneWidget);
    expect(add(tester).onPressed, isNull);
    await tester.tap(find.byKey(const Key('staff-admin-confirm')));
    await tester.pumpAndSettle();
    expect(add(tester).onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('staff-admin-reason')),
      'short',
    );
    await tester.pumpAndSettle();
    expect(add(tester).onPressed, isNull);
    expect(find.text('Write at least 10 characters.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('staff-admin-reason')),
      'Backup founder for continuity',
    );
    await tester.pumpAndSettle();
    expect(add(tester).onPressed, isNotNull);
  });

  testWidgets('Add role on a member fixes the email and looks it up', (
    tester,
  ) async {
    await _pump(
      tester,
      overrides: [
        staffLookupProvider.overrideWithValue(
          _lookup(_found(roles: ['REVIEWER'])),
        ),
      ],
    );
    await tester.tap(find.byKey(const Key('staff-$_uid-add-role')));
    await tester.pumpAndSettle();
    final field = tester.widget<TextField>(
      find.byKey(const Key('staff-email')),
    );
    expect(field.readOnly, isTrue);
    expect(field.controller!.text, 'asha@heymey.app');
    expect(find.byKey(const Key('staff-current-roles')), findsOneWidget);
  });

  testWidgets('your own row hides role and authenticator actions', (
    tester,
  ) async {
    await _pump(tester, viewer: _uid);
    expect(find.byKey(const Key('staff-$_uid-add-role')), findsNothing);
    expect(find.byKey(const Key('staff-$_uid-reset-2fa')), findsNothing);
    final chip = tester.widget<InputChip>(
      find.byKey(const Key('staff-$_uid-REVIEWER')),
    );
    expect(chip.onDeleted, isNull);
    expect(find.byKey(const Key('staff-self-note')), findsOneWidget);
  });

  testWidgets('another admin sees all actions on a member', (tester) async {
    await _pump(tester, viewer: _selfId);
    expect(find.byKey(const Key('staff-$_uid-add-role')), findsOneWidget);
    expect(find.byKey(const Key('staff-$_uid-reset-2fa')), findsOneWidget);
  });

  testWidgets('the matrix states the reason, sign-in, self and Ops rules', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byKey(const Key('staff-matrix')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('role-rules')), findsOneWidget);
    expect(find.textContaining('written reason'), findsOneWidget);
    expect(find.textContaining('last 30 minutes'), findsOneWidget);
    expect(find.textContaining('cannot change your own roles'), findsOneWidget);
    expect(find.textContaining('Ops cannot show'), findsOneWidget);
  });

  test('server codes become plain messages', () {
    String m(String c) => staffErrorMessage(HmApiException(c, 'raw'));
    expect(
      m('SELF_ROLE_EDIT'),
      'You cannot change your own roles. Ask another admin.',
    );
    expect(m('REASON_REQUIRED'), contains('reason'));
    expect(m('DESK_REAUTH_REQUIRED'), contains('sign in to Desk again'));
    expect(m('LAST_ADMIN'), contains('last Admin'));
    expect(m('SELF_LOCKOUT'), contains('own Admin'));
    expect(m('ROLE_NOT_ALLOWED'), contains('cannot hold'));
    expect(m('SOMETHING_ELSE'), 'raw');
  });
}
