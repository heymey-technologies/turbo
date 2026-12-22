import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';

const idA = '0193a000-0000-7000-8000-000000000001';
const idB = '0193a000-0000-7000-8000-000000000002';
const idC = '0193a000-0000-7000-8000-000000000003';

String ago(Duration d) => DateTime.now().subtract(d).toUtc().toIso8601String();

Map<String, dynamic> row(
  String id,
  String name, {
  String plan = 'free',
  String? last,
  bool restricted = false,
  List<String> tracks = const ['TNPSC_G4'],
}) => {
  'id': id,
  'displayName': name,
  'avatarKey': null,
  'tracks': tracks,
  'plan': plan,
  'joinedAt': '2026-11-01T00:00:00.000Z',
  'lastActiveAt': last,
  'restricted': restricted,
};

Map<String, dynamic> detail({bool restricted = false}) => {
  'profile': {
    'id': idA,
    'displayName': 'Asha',
    'avatarKey': null,
    'joinedAt': '2026-11-01T00:00:00.000Z',
    'lastActiveAt': restricted ? null : ago(const Duration(hours: 2)),
    'plan': 'pro',
    'planEndsAt': '2027-01-01T00:00:00.000Z',
    'ageBand': restricted ? 'under_18' : '25_34',
    'onboarding': 'complete',
    'dailyGoalMinutes': 90,
    'maskedEmail': 'a•••@gmail.com',
    'isGuest': false,
    'restricted': restricted,
  },
  'tracks': [
    {
      'examCode': 'TNPSC_G4',
      'isMain': true,
      'readiness': restricted
          ? null
          : {
              'day': '2026-12-07',
              'label': 'building',
              'coverage': 40,
              'memory': 30,
              'examPerformance': null,
              'speed': null,
              'litPct': 40,
              'steadyPct': 10,
              'goldPct': 0,
            },
    },
  ],
  'activity': restricted
      ? null
      : {
          'studyDays': [
            for (var i = 0; i < 14; i++)
              {
                'day': '2026-11-${(25 + i).toString().padLeft(2, '0')}'
                    .replaceFirst('2026-11-3', '2026-12-0'),
                'minutes': i == 13 ? 45 : 0,
              },
          ],
          'totalStudyMinutes': 200,
          'lamps': {
            'lit': 5,
            'steady': 2,
            'gold': 1,
            'bright': 4,
            'dimming': 1,
            'dim': 0,
          },
          'practice': {'answered': 40, 'correct': 30, 'accuracyPct': 75},
          'mocks': {
            'taken': 2,
            'recent': [
              {
                'id': idB,
                'title': 'Group 4 Mock 1',
                'submittedAt': '2026-12-05T10:00:00.000Z',
                'scorePct': 60,
                'correct': 60,
                'wrong': 20,
              },
            ],
          },
          'activeDays30': 4,
          'currentStreak': 3,
          'timeline': [
            {
              'at': ago(const Duration(hours: 1)),
              'kind': 'lit_pass',
              'label': 'Passed the Lit check: Preamble',
            },
          ],
        },
  'squads': restricted
      ? <Map<String, dynamic>>[]
      : [
          {
            'id': idC,
            'name': 'Night owls',
            'role': 'member',
            'joinedAt': '2026-12-07T09:00:00.000Z',
          },
        ],
  'tickets': {'total': 3, 'open': 1},
};

Future<void> pump(
  WidgetTester tester,
  Widget child, {
  List<Override> overrides = const [],
  Size size = const Size(1300, 1100),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [...overrides],
      child: MaterialApp(
        theme: HmTheme.dark(),
        builder: (context, c) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: c!,
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('list shows banner, rows, plan chips and last active', (
    tester,
  ) async {
    await pump(
      tester,
      const UsersScreen(),
      overrides: [
        deskUsersFetchProvider.overrideWithValue(
          (f, c) async => {
            'items': [
              row(
                idA,
                'Asha',
                plan: 'pro',
                last: ago(const Duration(hours: 2)),
              ),
              row(idB, 'Kumar', tracks: const []),
              row(idC, 'Minor', restricted: true),
            ],
            'nextCursor': null,
          },
        ),
      ],
    );
    expect(find.text('Staff view. Access is logged.'), findsOneWidget);
    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('Pro'), findsOneWidget);
    expect(find.text('Free'), findsNWidgets(2));
    expect(find.text('Active 2h ago'), findsOneWidget);
    expect(find.text('Never opened the app'), findsOneWidget);
    expect(find.text('No track chosen yet'), findsOneWidget);
    expect(find.text('Activity hidden (under 18)'), findsOneWidget);
    expect(find.text('3 learners shown'), findsOneWidget);
    // No email anywhere on the list.
    expect(find.textContaining('@'), findsNothing);
  });

  testWidgets('search and filters ask the server, clearing resets them', (
    tester,
  ) async {
    final asked = <UsersFilters>[];
    await pump(
      tester,
      const UsersScreen(),
      overrides: [
        deskUsersFetchProvider.overrideWithValue((f, c) async {
          asked.add(f);
          return {'items': <Map<String, dynamic>>[], 'nextCursor': null};
        }),
      ],
    );
    expect(find.text('No learners yet.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('users-search')), 'asha');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(asked.last.q, 'asha');
    expect(find.text('No learner matches these filters.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('filters-clear')));
    await tester.pumpAndSettle();
    expect(asked.last.q, '');
    expect(asked.last.plan, isNull);
  });

  testWidgets('load more appends the next page with its cursor', (
    tester,
  ) async {
    final cursors = <String?>[];
    await pump(
      tester,
      const UsersScreen(),
      overrides: [
        deskUsersFetchProvider.overrideWithValue((f, c) async {
          cursors.add(c);
          return c == null
              ? {
                  'items': [row(idA, 'Asha')],
                  'nextCursor': 'next-1',
                }
              : {
                  'items': [row(idB, 'Kumar')],
                  'nextCursor': null,
                };
        }),
      ],
    );
    expect(find.text('Kumar'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('users-load-more')));
    await tester.tap(find.byKey(const Key('users-load-more')));
    await tester.pumpAndSettle();
    expect(cursors, [null, 'next-1']);
    expect(find.text('Asha'), findsOneWidget);
    expect(find.text('Kumar'), findsOneWidget);
    expect(find.byKey(const Key('users-load-more')), findsNothing);
  });

  testWidgets('a failed load shows a reason and retry recovers', (
    tester,
  ) async {
    var calls = 0;
    await pump(
      tester,
      const UsersScreen(),
      overrides: [
        deskUsersFetchProvider.overrideWithValue((f, c) async {
          calls++;
          if (calls == 1) throw Exception('offline');
          return {
            'items': [row(idA, 'Asha')],
            'nextCursor': null,
          };
        }),
      ],
    );
    expect(find.textContaining('Check your connection'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Asha'), findsOneWidget);
  });

  testWidgets('tapping a row opens the learner page with tiles and chart', (
    tester,
  ) async {
    await pump(
      tester,
      const UsersScreen(),
      overrides: [
        deskUsersFetchProvider.overrideWithValue(
          (f, c) async => {
            'items': [row(idA, 'Asha', plan: 'pro')],
            'nextCursor': null,
          },
        ),
        deskUserDetailProvider.overrideWith((ref, id) async => detail()),
      ],
    );
    await tester.tap(find.byKey(const Key('user-$idA')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('users-banner')), findsOneWidget);
    expect(find.text('3h 20m'), findsOneWidget); // total study time
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('Passed the Lit check: Preamble'), findsOneWidget);
    expect(find.text('Night owls'), findsOneWidget);
    expect(find.text('3 in all, 1 open.'), findsOneWidget);
    expect(find.text('25 to 34'), findsOneWidget);
    expect(find.text('a•••@gmail.com'), findsOneWidget);
    expect(find.byType(StudyBars), findsOneWidget);
    await tester.tap(find.byKey(const Key('users-back')));
    await tester.pumpAndSettle();
    expect(find.text('Users'), findsOneWidget);
  });

  testWidgets('revealing the email needs a reason of 5 characters', (
    tester,
  ) async {
    final asked = <String>[];
    await pump(
      tester,
      const UserDetailScreen(id: idA, onBack: _noop),
      overrides: [
        deskUserDetailProvider.overrideWith((ref, id) async => detail()),
        deskCanRevealEmailProvider.overrideWithValue(true),
        deskUserRevealProvider.overrideWithValue((id, reason) async {
          asked.add('$id|$reason');
          return 'asha@example.com';
        }),
      ],
    );
    await tester.ensureVisible(find.byKey(const Key('users-reveal')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('users-reveal')));
    await tester.pumpAndSettle();
    final confirm = find.byKey(const Key('users-reveal-confirm'));
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('users-reveal-reason')), 'abc');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('users-reveal-reason')),
      'send to a@b.com please',
    );
    await tester.pump();
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('users-reveal-reason')),
      'Ticket 1405 asks to change it',
    );
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(asked, ['$idA|Ticket 1405 asks to change it']);
    expect(find.text('asha@example.com'), findsOneWidget);
    expect(find.byKey(const Key('users-reveal')), findsNothing);
  });

  testWidgets('Ops sees only the masked email and no Reveal button', (
    tester,
  ) async {
    await pump(
      tester,
      const UserDetailScreen(id: idA, onBack: _noop),
      overrides: [
        deskUserDetailProvider.overrideWith((ref, id) async => detail()),
        deskCanRevealEmailProvider.overrideWithValue(false),
      ],
    );
    expect(find.text('a•••@gmail.com'), findsOneWidget);
    expect(find.byKey(const Key('users-reveal')), findsNothing);
    expect(find.byKey(const Key('users-email-note')), findsOneWidget);
  });

  testWidgets('an under-18 account shows no activity', (tester) async {
    await pump(
      tester,
      const UserDetailScreen(id: idA, onBack: _noop),
      overrides: [
        deskUserDetailProvider.overrideWith(
          (ref, id) async => detail(restricted: true),
        ),
      ],
    );
    expect(find.byKey(const Key('users-restricted')), findsOneWidget);
    expect(find.byKey(const Key('users-timeline')), findsNothing);
    expect(find.byType(StudyBars), findsNothing);
    expect(find.text('Study time'), findsNothing);
  });

  testWidgets('detail failure shows retry', (tester) async {
    var calls = 0;
    await pump(
      tester,
      const UserDetailScreen(id: idA, onBack: _noop),
      overrides: [
        deskUserDetailProvider.overrideWith((ref, id) async {
          calls++;
          if (calls == 1) throw Exception('boom');
          return detail();
        }),
      ],
    );
    expect(find.text('Try again'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Asha'), findsWidgets);
  });

  for (final size in [const Size(380, 900), const Size(1400, 1000)]) {
    testWidgets(
      'detail has no overflow at 200% text on ${size.width.toInt()} wide',
      (tester) async {
        await pump(
          tester,
          const UserDetailScreen(id: idA, onBack: _noop),
          size: size,
          textScale: 2,
          overrides: [
            deskUserDetailProvider.overrideWith((ref, id) async => detail()),
          ],
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Asha'), findsWidgets);
      },
    );

    testWidgets(
      'list has no overflow at 200% text on ${size.width.toInt()} wide',
      (tester) async {
        await pump(
          tester,
          const UsersScreen(),
          size: size,
          textScale: 2,
          overrides: [
            deskUsersFetchProvider.overrideWithValue(
              (f, c) async => {
                'items': [
                  row(
                    idA,
                    'A very long display name that keeps going',
                    plan: 'pro',
                    last: ago(const Duration(days: 3)),
                    tracks: const ['TNPSC_G4', 'SSC_CGL', 'IBPS_PO'],
                  ),
                ],
                'nextCursor': null,
              },
            ),
          ],
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  test('formatting helpers', () {
    expect(usersMinutes(0), '0m');
    expect(usersMinutes(60), '1h');
    expect(usersMinutes(125), '2h 5m');
    expect(usersAgeBand('under_18'), 'Under 18');
    expect(usersAgeBand('weird'), 'Not given');
    expect(usersDayShort('2026-12-08'), '8 Dec');
  });
}

void _noop() {}
