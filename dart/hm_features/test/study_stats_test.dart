import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// My study stats (Phase 5): parsing, honest empty states, calendar files and goldens (light and dark, 100% and
/// 200% text). Regenerate goldens with: flutter test --update-goldens test/study_stats_test.dart
void main() {
  Map<String, dynamic> week({int seconds = 5400, List<int>? days}) => {
    'focusSeconds': seconds,
    'goalMinutes': 60,
    'days': [
      for (var i = 0; i < 7; i++)
        {
          'day': i == 0 ? '2026-11-30' : '2026-12-0$i',
          'focusSeconds': (days ?? [3600, 1800, 0, 0, 0, 0, 0])[i],
        },
    ],
  };

  Map<String, dynamic> month({bool empty = false}) => {
    'sessions': empty ? 0 : 6,
    'subjects': empty
        ? <Object>[]
        : [
            {'subject': 'Polity', 'focusSeconds': 7200},
            {'subject': 'History', 'focusSeconds': 3600},
          ],
    'days': [
      for (var d = 1; d <= 31; d++)
        {
          'day': '2026-12-${d.toString().padLeft(2, '0')}',
          'focusSeconds': empty ? 0 : (d % 5 == 0 ? 7800 : (d % 3) * 1500),
        },
    ],
    'hours': [
      for (var h = 0; h < 24; h++)
        empty ? 0 : (h == 6 ? 3600 : (h == 19 ? 1800 : 0)),
    ],
  };

  final practice = PracticeTrendStats.fromJson({
    'weeks': [
      for (var i = 0; i < 8; i++)
        {
          'weekStart':
              '2026-10-${(12 + i * 7).clamp(1, 31).toString().padLeft(2, '0')}',
          'answered': i == 2 ? 0 : 20 + i,
          'correct': i == 2 ? 0 : 10 + i,
          'accuracyPct': i == 2 ? null : ((10 + i) * 100 / (20 + i)).round(),
        },
    ],
    'totalAnswered': 180,
    'totalCorrect': 95,
  });

  final mocks = MockTrendStats.fromJson({
    'items': [
      {
        'title': 'Group 4 full mock 2',
        'status': 'submitted',
        'startedAt': '2026-11-20T04:00:00Z',
        'scoreDisplay': '121.5',
      },
      {
        'title': 'Group 4 full mock 1',
        'status': 'submitted',
        'startedAt': '2026-11-10T04:00:00Z',
        'scoreDisplay': '98',
      },
      {
        'title': 'Still going',
        'status': 'in_progress',
        'startedAt': '2026-11-25T04:00:00Z',
        'scoreDisplay': null,
      },
    ],
  });

  group('data', () {
    test('week goal is the daily goal times seven', () {
      final s = FocusTimeStats.fromJson(week(), month());
      expect(s.weekGoalSeconds, 60 * 7 * 60);
      expect(s.weekGoalMet, isFalse);
      expect(
        FocusTimeStats.fromJson(week(seconds: 25200), month()).weekGoalMet,
        isTrue,
      );
    });

    test('zero study never counts as meeting the goal', () {
      final s = FocusTimeStats.fromJson({
        ...week(seconds: 0),
        'goalMinutes': 0,
      }, month(empty: true));
      expect(s.weekGoalMet, isFalse);
      expect(s.monthStudyDays, 0);
    });

    test('best time of day picks the part with most focus, null when none', () {
      final hours = List.filled(24, 0)
        ..[6] = 3600
        ..[19] = 1800;
      expect(bestDayPart(hours)?.part.name, 'Early morning');
      expect(bestDayPart(List.filled(24, 0)), isNull);
      final night = List.filled(24, 0)
        ..[23] = 600
        ..[2] = 600;
      expect(bestDayPart(night)?.part.name, 'Night');
      expect(bestDayPart(night)?.seconds, 1200);
    });

    test('mock trend keeps submitted scores only, oldest first', () {
      expect(mocks.scores.map((s) => s.score), [98, 121.5]);
    });

    test('practice weeks keep null accuracy for empty weeks', () {
      expect(practice.weeks[2].accuracyPct, isNull);
      expect(practice.thisWeekAccuracy, isNotNull);
    });
  });

  group('calendar', () {
    test('an all-day exam date and timed study blocks as .ics', () {
      final exam = examCalendarEvent({
        'examCode': 'tnpsc-group-4',
        'examDate': '2026-12-20',
      });
      final blocks = studyBlockEvents([
        {
          'id': 'a',
          'title': 'Article 14-18',
          'subject': 'Polity',
          'plannedMinutes': 30,
          'done': false,
        },
        {'id': 'b', 'title': 'Done one', 'done': true},
        {'id': 'c', 'title': 'Revise; notes, maps', 'done': false},
      ], startAt: DateTime.utc(2026, 12, 1, 1, 30));
      expect(blocks, hasLength(2));
      expect(blocks[1].start, DateTime.utc(2026, 12, 1, 2, 10));
      expect(blocks[1].endOrDefault, DateTime.utc(2026, 12, 1, 2, 55));
      final ics = buildIcs([exam, ...blocks], now: DateTime.utc(2026, 11, 30));
      expect(ics, startsWith('BEGIN:VCALENDAR\r\n'));
      expect(ics, contains('DTSTART;VALUE=DATE:20261220\r\n'));
      expect(ics, contains('DTEND;VALUE=DATE:20261221\r\n'));
      expect(ics, contains('DTSTART:20261201T013000Z\r\n'));
      expect(ics, contains(r'SUMMARY:Study: Revise\; notes\, maps'));
      expect(ics, contains('UID:task-a@heymey.app'));
      expect('BEGIN:VEVENT'.allMatches(ics), hasLength(3));
      expect(ics.split('\r\n').every((l) => l.length <= 75), isTrue);
    });

    test('long lines fold at 75 characters', () {
      final folded = icsFold('X' * 200);
      expect(folded.split('\r\n ').first.length, 75);
      expect(folded.replaceAll('\r\n ', ''), 'X' * 200);
    });
  });

  group('screen', () {
    Future<void> pump(
      WidgetTester tester,
      Widget body, {
      ThemeData? theme,
      double textScale = 1,
      Size size = const Size(412, 2200),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: theme ?? HmTheme.light(),
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                child: Scaffold(body: body),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    StudyStatsBody full() => StudyStatsBody(
      focus: AsyncData(FocusTimeStats.fromJson(week(), month())),
      practice: AsyncData(practice),
      mocks: AsyncData(mocks),
      lamps: const AsyncData(LampCounts(lit: 12, gold: 3, total: 40)),
    );

    testWidgets('shows real numbers and Mey thinking under the goal', (
      tester,
    ) async {
      await pump(tester, full());
      expect(find.textContaining('to go for this week'), findsOneWidget);
      expect(find.text('Early morning'), findsOneWidget);
      expect(find.text('3 Gold'), findsOneWidget);
      expect(find.byKey(const Key('stats-month-days')), findsOneWidget);
    });

    testWidgets('empty sources say so plainly and offer a next step', (
      tester,
    ) async {
      var started = 0;
      await pump(
        tester,
        StudyStatsBody(
          focus: AsyncData(
            FocusTimeStats.fromJson(
              week(seconds: 0, days: List.filled(7, 0)),
              month(empty: true),
            ),
          ),
          practice: AsyncData(
            PracticeTrendStats.fromJson({
              'weeks': <Object>[],
              'totalAnswered': 0,
              'totalCorrect': 0,
            }),
          ),
          mocks: const AsyncData(MockTrendStats([])),
          lamps: const AsyncData(null),
          onStartFocus: () => started++,
        ),
      );
      expect(
        find.textContaining('No focus sessions this week yet'),
        findsOneWidget,
      );
      expect(find.textContaining('No mocks submitted yet'), findsOneWidget);
      expect(find.text('Pick your exam to see your lamps.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('stats-start-focus')));
      expect(started, 1);
    });

    testWidgets('one failed source does not hide the others', (tester) async {
      await pump(
        tester,
        StudyStatsBody(
          focus: AsyncData(FocusTimeStats.fromJson(week(), month())),
          practice: AsyncError(Exception('x'), StackTrace.empty),
          mocks: AsyncData(mocks),
          lamps: const AsyncData(LampCounts(lit: 1, gold: 0, total: 4)),
          onRetry: () {},
        ),
      );
      expect(find.text('Could not load this.'), findsOneWidget);
      expect(find.text('latest score'), findsOneWidget);
    });

    for (final (name, theme) in [
      ('light', HmTheme.light()),
      ('dark', HmTheme.dark()),
    ]) {
      testWidgets('study stats golden ($name)', (tester) async {
        await pump(tester, full(), theme: theme);
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/study_stats_$name.png'),
        );
      });
      testWidgets('study stats golden ($name, 200% text)', (tester) async {
        await pump(
          tester,
          full(),
          theme: theme,
          textScale: 2,
          size: const Size(360, 4200),
        );
        await expectLater(
          find.byType(Scaffold),
          matchesGoldenFile('goldens/study_stats_${name}_large_text.png'),
        );
      });
    }
  });
}
