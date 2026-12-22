// Desk: distracting apps list for Focus blocking (CLAUDE.md 10a, item 10).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class DeskCalls {
  final rows = <Map<String, dynamic>>[
    {
      'packageName': 'com.instagram.android',
      'name': 'Instagram',
      'category': 'social',
      'defaultBlocked': true,
      'active': true,
    },
    {
      'packageName': 'com.whatsapp',
      'name': 'WhatsApp',
      'category': 'chat',
      'defaultBlocked': false,
      'active': false,
    },
  ];
  final saved = <Map<String, Object?>>[];
  final removed = <String>[];
  Object? failSave;
}

Future<DeskCalls> pumpScreen(WidgetTester tester, {DeskCalls? calls}) async {
  final c = calls ?? DeskCalls();
  tester.view.physicalSize = const Size(1400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        focusAppsDeskApiProvider.overrideWithValue((
          list: () async => c.rows,
          save: (e) async {
            if (c.failSave case final f?) throw f;
            c.saved.add(e);
          },
          remove: (p) async => c.removed.add(p),
        )),
      ],
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: const Scaffold(body: FocusAppsDeskScreen()),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

void main() {
  testWidgets('lists entries with category, default and hidden state', (
    tester,
  ) async {
    await pumpScreen(tester);
    expect(find.text('Instagram'), findsOneWidget);
    expect(
      find.textContaining('com.whatsapp · Chat · open by default'),
      findsOneWidget,
    );
    expect(find.text('Hidden'), findsOneWidget);
  });

  testWidgets('adds an entry and checks the package name first', (
    tester,
  ) async {
    final c = await pumpScreen(tester);
    await tester.tap(find.byKey(const Key('focus-app-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('focus-app-package')), 'bad');
    await tester.tap(find.byKey(const Key('focus-app-save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Use the Android package name'), findsOneWidget);
    expect(find.text('Type the app name learners see'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('focus-app-package')),
      'com.supercell.clashofclans',
    );
    await tester.enterText(
      find.byKey(const Key('focus-app-name')),
      'Clash of Clans',
    );
    await tester.tap(find.byKey(const Key('focus-app-save')));
    await tester.pumpAndSettle();
    expect(c.saved.single, {
      'packageName': 'com.supercell.clashofclans',
      'name': 'Clash of Clans',
      'category': 'social',
      'defaultBlocked': true,
      'active': true,
    });
    expect(find.text('Added Clash of Clans'), findsOneWidget);
  });

  testWidgets('edits an entry by tapping it', (tester) async {
    final c = await pumpScreen(tester);
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('focus-app-active')));
    await tester.tap(find.byKey(const Key('focus-app-save')));
    await tester.pumpAndSettle();
    expect(c.saved.single['packageName'], 'com.whatsapp');
    expect(c.saved.single['active'], isTrue);
    expect(c.saved.single['defaultBlocked'], isFalse);
  });

  testWidgets('removes an entry after confirming', (tester) async {
    final c = await pumpScreen(tester);
    await tester.tap(
      find.byKey(const Key('focus-app-remove-com.instagram.android')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('focus-app-remove-confirm')));
    await tester.pumpAndSettle();
    expect(c.removed, ['com.instagram.android']);
  });

  testWidgets('shows the server reason when a save is refused', (tester) async {
    final c = DeskCalls()
      ..failSave = const HmApiException(
        'ESSENTIAL_APP',
        'Phone, messages, maps, banking and HeyMey can never be blocked.',
        statusCode: 409,
      );
    await pumpScreen(tester, calls: c);
    await tester.tap(find.text('Instagram'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('focus-app-save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('can never be blocked'), findsOneWidget);
  });

  testWidgets('search filters by name or package', (tester) async {
    await pumpScreen(tester);
    await tester.enterText(find.byKey(const Key('focus-app-search')), 'whats');
    await tester.pumpAndSettle();
    expect(find.text('Instagram'), findsNothing);
    expect(find.text('WhatsApp'), findsOneWidget);
  });

  test('the section is open to Ops and Admin only', () {
    expect(DeskSection.focusApps.openTo(['OPS']), isTrue);
    expect(DeskSection.focusApps.openTo(['ADMIN']), isTrue);
    expect(DeskSection.focusApps.openTo(['SUPPORT_AGENT']), isFalse);
  });
}
