import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

Future<void> pump(
  WidgetTester tester,
  Widget child,
  List<Object> overrides,
) async {
  tester.view.physicalSize = const Size(1400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides.cast(),
      child: MaterialApp(
        theme: HmTheme.dark(),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the author cannot approve their own alert', (tester) async {
    await pump(tester, const ExamAlertsScreen(), [
      alertDraftsProvider.overrideWith(
        (_) async => [
          {
            'id': '0193a000-0000-7000-8000-000000000101',
            'examCode': 'tnpsc-group-4',
            'kind': 'notification',
            'title': 'Group 4 notification out',
            'summary': 'TNPSC published the Group 4 notification.',
            'officialUrl': 'https://www.tnpsc.gov.in/notifications',
            'status': 'waiting',
            'createdAt': '2026-11-29T10:00:00Z',
            'mine': true,
          },
        ],
      ),
      sentAlertsProvider.overrideWith((_) async => []),
    ]);
    expect(find.text('Group 4 notification out'), findsOneWidget);
    expect(find.text('Someone else must approve your alert.'), findsOneWidget);
    final approve = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(
          const Key('draft-0193a000-0000-7000-8000-000000000101-approve'),
        ),
        matching: find.byType(FilledButton),
      ),
    );
    expect(approve.onPressed, isNull);
  });

  testWidgets('money flags are locked and only Admins change flags', (
    tester,
  ) async {
    await pump(tester, const FlagsScreen(isAdmin: true), [
      deskToursSeenProvider.overrideWith((_) async => {'flags'}),
      appUpdatesProvider.overrideWith(
        (_) async => const AppUpdatesView(
          githubVersion: '0.1.0',
          githubBuild: 482000,
          githubPublishedAt: null,
          offer: true,
          minBuild: 0,
          playLatest: 0,
          playMin: 0,
          notes: '',
        ),
      ),
      settingsProvider.overrideWith(
        (_) async => {
          'items': [
            {
              'key': 'referrals.monthly_cap',
              'description': 'Rewarded invites a month.',
              'kind': 'int',
              'value': 20,
              'default': 20,
              'min': 0,
              'max': 200,
            },
          ],
        },
      ),
      flagsProvider.overrideWith(
        (_) async => {
          'flags': [
            {
              'key': 'billing.live',
              'description': 'Real payments.',
              'enabled': false,
              'locked': true,
              'updatedAt': null,
            },
            {
              'key': 'store.enabled',
              'description': 'Shows the Store tab.',
              'enabled': true,
              'locked': false,
              'updatedAt': null,
            },
          ],
          'switches': [
            {
              'key': 'pause_games',
              'description': 'Pause all games at once.',
              'on': false,
              'reason': null,
              'updatedAt': null,
            },
          ],
        },
      ),
    ]);
    final billing = tester.widget<SwitchListTile>(
      find.byKey(const Key('flag-billing.live')),
    );
    expect(billing.onChanged, isNull);
    final store = tester.widget<SwitchListTile>(
      find.byKey(const Key('flag-store.enabled')),
    );
    expect(store.onChanged, isNotNull);
    expect(find.textContaining('Founder approval required'), findsOneWidget);
    // The App updates card sits above Settings, so scroll down to it.
    await tester.scrollUntilVisible(
      find.byKey(const Key('setting-referrals.monthly_cap')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.byKey(const Key('setting-referrals.monthly_cap')),
      findsOneWidget,
    );
  });

  testWidgets('the command palette filters pages', (tester) async {
    await pump(
      tester,
      const DeskCommandPalette(
        sections: [DeskSection.home, DeskSection.support, DeskSection.audit],
      ),
      [],
    );
    await tester.enterText(find.byKey(const Key('palette-input')), 'aud');
    await tester.pump();
    expect(find.byKey(const Key('palette-audit')), findsOneWidget);
    expect(find.byKey(const Key('palette-support')), findsNothing);
  });
}
