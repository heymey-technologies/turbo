import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

final t0 = DateTime.utc(2026, 11, 30, 4, 30);
DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

Future<void> pump(
  WidgetTester tester,
  Widget child,
  List<Object> overrides,
) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: overrides.cast(),
      child: MaterialApp(theme: HmTheme.light(), home: child),
    ),
  );
  await tester.pumpAndSettle();
}

class _NoBlocker implements FocusBlocker {
  @override
  bool get isSupported => false;
  @override
  Stream<String> get blocked => const Stream.empty();
  @override
  Future<bool> canDrawOverlays() async => false;
  @override
  Future<bool> hasUsageAccess() async => false;
  @override
  Future<List<InstalledApp>> installedApps() async => const [];
  @override
  Future<Uint8List?> appIcon(String package) async => null;
  @override
  Future<void> openOverlaySettings() async {}
  @override
  Future<void> openUsageAccess() async {}
  @override
  Future<bool> start({
    required List<String> blocked,
    required DateTime endsAt,
    required String subject,
  }) async => false;
  @override
  Future<void> stop() async {}
}

void main() {
  group('FocusEngine', () {
    test(
      'pomodoro: 25 min focus, 5 min break, then focus again until the plan is done',
      () {
        final e = FocusEngine(
          mode: 'pomodoro',
          plannedMinutes: 50,
          startedAt: t0,
        );
        expect(e.tick(at(24 * 60)), isFalse);
        expect(e.phase, FocusPhase.focus);
        e.tick(at(25 * 60));
        expect(e.phase, FocusPhase.breakTime);
        expect(e.focusSeconds(at(25 * 60)), 1500);
        e.tick(at(30 * 60));
        expect(e.phase, FocusPhase.focus);
        expect(e.breakSeconds(at(30 * 60)), 300);
        expect(e.tick(at(55 * 60 + 10)), isTrue);
        expect(e.focusSeconds(at(56 * 60)), 3000);
      },
    );

    test('pausing counts as break and stops the focus clock', () {
      final e = FocusEngine(
        mode: 'stopwatch',
        plannedMinutes: 30,
        startedAt: t0,
      );
      e.pause(at(600));
      expect(e.focusSeconds(at(900)), 600);
      e.resume(at(900));
      expect(e.breakSeconds(at(900)), 300);
      expect(e.focusSeconds(at(1000)), 700);
      e.end(at(1000));
      expect(e.phase, FocusPhase.done);
    });

    test('clock and hours text', () {
      expect(clockText(65), '01:05');
      expect(clockText(3725), '1:02:05');
      expect(hoursText(5400), '1h 30m');
    });
  });

  testWidgets('Help lists my requests with their status', (tester) async {
    await pump(
      tester,
      HelpScreen(onOpenTicket: (_) {}, onNewTicket: () {}, onOpenLimits: () {}),
      [
        myTicketsProvider.overrideWith(
          (_) async => [
            {
              'id': 't1',
              'number': 1405,
              'subject': 'Mock result not loading',
              'category': 'technical',
              'status': 'waiting_on_user',
              'updatedAt': '2026-11-29T10:00:00Z',
            },
          ],
        ),
      ],
    );
    expect(find.text('Mock result not loading'), findsOneWidget);
    expect(find.text('We replied'), findsOneWidget);
    expect(find.byKey(const Key('help-limits')), findsOneWidget);
  });

  testWidgets('No warnings shows an all-good state', (tester) async {
    await pump(tester, const MyLimitsScreen(), [
      mySanctionsProvider.overrideWith((_) async => []),
    ]);
    expect(find.text('All good'), findsOneWidget);
  });

  testWidgets('Squads home: no squads yet, nearby asks for a district', (
    tester,
  ) async {
    await pump(tester, SquadsHome(onOpenSquad: (_) {}), [
      mySquadsProvider.overrideWith((_) async => []),
      myNudgesProvider.overrideWith((_) async => []),
      myDistrictProvider.overrideWith((_) async => null),
      discoverProvider.overrideWith((ref, scope) async => []),
      squadRankingProvider.overrideWith(
        (_) async => {'examCode': 'tnpsc-group-4', 'items': <Object>[]},
      ),
    ]);
    expect(
      find.text('Pick your district to see squads near you.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('squads-create')), findsOneWidget);
    expect(find.textContaining('No open squads near you yet'), findsOneWidget);
  });

  testWidgets('Study Timer home shows today and explains blocking off Android', (
    tester,
  ) async {
    await pump(
      tester,
      FocusHome(
        onStartSession: (_, _) {},
        onResume: (_) {},
        onOpenStats: () {},
        onOpenPlanner: () {},
        onOpenSquads: () {},
        onOpenAllowedApps: () {},
      ),
      [
        focusBlockerProvider.overrideWithValue(_NoBlocker()),
        focusPrefsProvider.overrideWith(_FakePrefs.new),
        focusSubjectsProvider.overrideWith((ref) async => focusSubjects),
        currentFocusProvider.overrideWith((_) async => null),
        focusTasksProvider.overrideWith((ref, day) async => []),
        focusStatsProvider.overrideWith(
          (ref, unit) async => {
            'todaySeconds': 3600,
            'goalMinutes': 120,
            'exams': [
              {
                'examCode': 'tnpsc-group-4',
                'examDate': '2026-12-20',
                'daysLeft': 21,
                'isMain': true,
              },
            ],
          },
        ),
      ],
    );
    expect(find.text('D-21'), findsOneWidget);
    expect(find.text('Daily goal: 2h 0m'), findsOneWidget);
    // The merged Study screen is a longer list now, so scroll down to the blocking note and Start.
    final note = find.textContaining(
      'Blocking other apps works in the Android app',
    );
    await tester.scrollUntilVisible(note, 300);
    expect(note, findsOneWidget);
    expect(find.byKey(const Key('focus-start')), findsOneWidget);
  });
}

class _FakePrefs extends FocusPrefsNotifier {
  @override
  Future<FocusPrefs> build() async => FocusPrefs.empty;
}
