import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

/// Release 2.3 engagement framework: next action rules, completion panel, milestones, memory, analytics queue.
void main() {
  final now = DateTime.utc(2026, 12, 3, 6); // 11:30 IST

  PlanItemView item({
    PlanItemKindView kind = PlanItemKindView.lesson,
    PlanItemStatusView status = PlanItemStatusView.pending,
    String? topicId = 't-polity-1',
  }) => PlanItemView(
    id: 'p1',
    day: DateTime(2026, 12, 3),
    kind: kind,
    examCode: 'tnpsc-group-4',
    topicId: topicId,
    title: 'Fundamental rights',
    minutes: 6,
    status: status,
  );

  TodayView today({bool hasPlan = true, PlanItemView? card, int relight = 0}) =>
      TodayView(
        day: DateTime(2026, 12, 3),
        rank: const RankView(
          level: 2,
          title: 'Lamplighter',
          xp: 120,
          xpForThisLevel: 100,
          xpForNextLevel: 300,
          note: '',
        ),
        todayCard: card ?? item(),
        relightCount: relight,
        relightMinutes: relight * 2,
        pocketSessions: const [5, 10],
        stretch: StretchView.normal,
        hasPlan: hasPlan,
      );

  group('computeNextActions', () {
    test('the plan item leads, with a reason and the exact route', () {
      final n = computeNextActions(
        NextActionInputs(now: now, today: today(), examCode: 'tnpsc-group-4'),
      );
      expect(n.primary.title, 'Fundamental rights');
      expect(n.primary.route, '/lesson/t-polity-1');
      expect(n.primary.minutes, 6);
      expect(n.primary.reason, isNotEmpty);
      expect(n.quick!.route, '/practice/tnpsc-group-4?size=5');
      expect(n.quick!.minutes, 2);
      expect(n.alternatives.length, lessThanOrEqualTo(2));
      expect(n.alternatives, isNot(contains(n.primary)));
    });

    test('a recent stop point wins and says where the learner stopped', () {
      final n = computeNextActions(
        NextActionInputs(
          now: now,
          today: today(),
          examCode: 'tnpsc-group-4',
          resume: ResumePoint(
            kind: NextActionKind.lesson,
            title: 'Preamble',
            route: '/lesson/t-pre',
            at: now.subtract(const Duration(minutes: 20)),
          ),
        ),
      );
      expect(n.primary.kind, NextActionKind.resume);
      expect(n.primary.verb, 'Continue');
      expect(n.primary.route, '/lesson/t-pre');
      expect(n.primary.reason, contains('a few minutes ago'));
    });

    test('an old stop point is ignored', () {
      final n = computeNextActions(
        NextActionInputs(
          now: now,
          today: today(),
          resume: ResumePoint(
            kind: NextActionKind.lesson,
            title: 'Preamble',
            route: '/lesson/t-pre',
            at: now.subtract(const Duration(days: 4)),
          ),
        ),
      );
      expect(n.primary.kind, isNot(NextActionKind.resume));
    });

    test('dimming lamps become a relight alternative', () {
      final n = computeNextActions(
        NextActionInputs(
          now: now,
          today: today(relight: 3),
          examCode: 'tnpsc-group-4',
        ),
      );
      final relight = n.alternatives.firstWhere(
        (a) => a.kind == NextActionKind.relight,
      );
      expect(relight.title, 'Relight 3 lamps');
      expect(relight.route, '/relight');
    });

    test(
      'no plan and no exam: plan setup first, the map always works, no quick option',
      () {
        final n = computeNextActions(
          NextActionInputs(now: now, today: today(hasPlan: false)),
        );
        expect(n.primary.kind, NextActionKind.setUpPlan);
        expect(n.quick, isNull);
        expect(n.alternatives.single.kind, NextActionKind.map);
      },
    );

    test('nothing known at all still gives a real place to start', () {
      final n = computeNextActions(NextActionInputs(now: now));
      expect(n.primary.route, '/map');
      expect(n.alternatives, isEmpty);
    });

    test('a done plan item gives way to the learning path', () {
      final n = computeNextActions(
        NextActionInputs(
          now: now,
          today: today(card: item(status: PlanItemStatusView.done)),
          examCode: 'tnpsc-group-4',
          continueTopic: (id: 't-2', name: 'Directive principles'),
        ),
      );
      expect(n.primary.title, 'Directive principles');
      expect(n.primary.route, '/lesson/t-2');
    });
  });

  group('afterActivity', () {
    test('the lesson just finished is not suggested again', () {
      final n = computeNextActions(
        NextActionInputs(
          now: now,
          today: today(relight: 2),
          examCode: 'tnpsc-group-4',
        ),
      );
      final after = afterActivity(
        n,
        const ActivityDone(
          kind: ActivityKind.litCheck,
          headline: 'Lamp lit',
          topicId: 't-polity-1',
        ),
      );
      expect(after.primary.topicId, isNot('t-polity-1'));
    });

    test('after the two-minute session the quick option is gone', () {
      final n = computeNextActions(
        NextActionInputs(now: now, today: today(), examCode: 'x'),
      );
      final after = afterActivity(
        n,
        const ActivityDone(kind: ActivityKind.quick, headline: 'Done'),
      );
      expect(after.quick, isNull);
    });
  });

  group('server next actions', () {
    test('parses the contract body and derives missing routes', () {
      final n = NextActions.fromJson({
        'primary': {
          'kind': 'lesson',
          'title': 'Preamble',
          'reason': 'Next in order.',
          'topicId': 't1',
          'minutes': 6,
        },
        'alternatives': [
          {'kind': 'relight', 'title': 'Relight 2 lamps', 'reason': 'Dimming.'},
          {'kind': 'mock', 'title': 'Mock', 'reason': 'Weekly.'},
          {
            'kind': 'pyq',
            'title': 'Old paper',
            'reason': 'x',
            'examCode': 'g4',
          },
        ],
        'quick': {
          'kind': 'quickRecall',
          'title': '5 quick questions',
          'reason': 'Two minutes.',
          'examCode': 'g4',
        },
      })!;
      expect(n.source, NextActionSource.server);
      expect(n.primary.route, '/lesson/t1');
      expect(n.alternatives.length, 2);
      expect(n.quick!.route, '/practice/g4?size=5');
    });

    test('rejects outside links and unknown kinds', () {
      expect(
        NextActions.fromJson({
          'primary': {
            'kind': 'lesson',
            'title': 'x',
            'route': 'https://evil.example',
          },
        }),
        isNull,
      );
      expect(
        NextActions.fromJson({
          'primary': {'kind': 'casino', 'title': 'x', 'route': '/x'},
        }),
        isNull,
      );
    });

    test('falls back to the device rules when the route is not live', () async {
      var calls = 0;
      final repo = FallbackNextActionRepository(() async {
        calls++;
        throw const HmApiException('NOT_FOUND', 'Not found', statusCode: 404);
      }, _FixedRepo());
      expect((await repo.next()).primary.title, 'From the phone');
      expect((await repo.next()).primary.title, 'From the phone');
      // After a 404 the server is not asked again until restart.
      expect(calls, 1);
    });
  });

  group('milestones', () {
    const practice = ActivityDone(
      kind: ActivityKind.practice,
      headline: 'Done',
      correct: 8,
      total: 10,
    );

    test('first lamp, 3 and 7 study days, each once', () {
      expect(
        milestonesFor(
          done: practice,
          activeDays: 1,
          seen: const {},
          previousBest: null,
          firstLampLit: true,
        ),
        [Milestone.firstLamp],
      );
      expect(
        milestonesFor(
          done: practice,
          activeDays: 3,
          seen: const {},
          previousBest: null,
        ),
        [Milestone.activeDays3],
      );
      expect(
        milestonesFor(
          done: practice,
          activeDays: 3,
          seen: {Milestone.activeDays3.name},
          previousBest: null,
        ),
        isEmpty,
      );
      expect(
        milestonesFor(
          done: practice,
          activeDays: 7,
          seen: const {},
          previousBest: null,
        ),
        [Milestone.activeDays7],
      );
    });

    test(
      'a personal best needs a real earlier score and 5 or more questions',
      () {
        expect(
          milestonesFor(
            done: practice,
            activeDays: 1,
            seen: const {},
            previousBest: 0.6,
          ),
          [Milestone.personalBest],
        );
        expect(
          milestonesFor(
            done: practice,
            activeDays: 1,
            seen: const {},
            previousBest: null,
          ),
          isEmpty,
        );
        expect(
          milestonesFor(
            done: const ActivityDone(
              kind: ActivityKind.practice,
              headline: 'Done',
              correct: 3,
              total: 3,
            ),
            activeDays: 1,
            seen: const {},
            previousBest: 0.1,
          ),
          isEmpty,
        );
        expect(bestAfter(0.6, practice), 0.8);
        expect(bestAfter(0.9, practice), 0.9);
      },
    );

    test('a hard question answered right', () {
      expect(
        milestonesFor(
          done: const ActivityDone(
            kind: ActivityKind.practice,
            headline: 'Done',
            hardCorrect: 1,
          ),
          activeDays: 1,
          seen: const {},
          previousBest: null,
        ),
        [Milestone.hardQuestion],
      );
    });

    test('study days are IST days, counted once', () {
      // 20:00 UTC on 2 Dec is 01:30 IST on 3 Dec.
      expect(istDayKey(DateTime.utc(2026, 12, 2, 20)), '2026-12-03');
      final days = addActiveDay(const [], now);
      expect(addActiveDay(days, now), days);
      expect(addActiveDay(days, now.add(const Duration(days: 1))).length, 2);
    });

    test('every milestone has plain words and no streak talk', () {
      for (final m in Milestone.values) {
        final c = milestoneCopy(m);
        expect(c.title, isNotEmpty);
        expect(
          '${c.title} ${c.subtitle}'.toLowerCase(),
          isNot(contains('streak')),
        );
      }
    });
  });

  group('memory', () {
    test('round trips and survives bad data', () {
      final m = EngageMemory(
        resume: ResumePoint(
          kind: NextActionKind.lesson,
          title: 'Preamble',
          route: '/lesson/t',
          at: now,
          minutes: 6,
        ),
        activeDays: const ['2026-12-03'],
        seen: const {'firstLamp'},
        best: 0.7,
        notifyAsked: true,
        reminderOn: true,
        reminderMinute: 1170,
        choices: const {'session': 'quick'},
      );
      final back = EngageMemory.fromJson(m.toJson());
      expect(back.resume!.route, '/lesson/t');
      expect(back.activeDays, ['2026-12-03']);
      expect(back.seen, {'firstLamp'});
      expect(back.best, 0.7);
      expect(back.notifyAsked, isTrue);
      expect(back.reminderMinute, 1170);
      expect(back.choices['session'], 'quick');
      expect(EngageMemory.fromJson('not json').activeDays, isEmpty);
      expect(EngageMemory.fromJson(null).reminderOn, isFalse);
    });

    test('is kept per learner', () async {
      final kv = MemoryKeyValue();
      await EngageStore(kv, 'a').write(const EngageMemory(best: 0.5));
      expect((await EngageStore(kv, 'b').read()).best, isNull);
      expect((await EngageStore(kv, 'a').read()).best, 0.5);
    });

    test(
      'finishing records the day, the best score and clears the stop point',
      () async {
        final kv = MemoryKeyValue();
        final c = ProviderContainer(
          overrides: [
            secureKeyValueProvider.overrideWithValue(kv),
            clockProvider.overrideWithValue(() => now),
            engageStoreProvider.overrideWithValue(EngageStore(kv, 'u1')),
          ],
        );
        addTearDown(c.dispose);
        final ctl = c.read(engageMemoryProvider.notifier);
        await c.read(engageMemoryProvider.future);
        await ctl.started(
          ResumePoint(
            kind: NextActionKind.lesson,
            title: 'Preamble',
            route: '/lesson/t1',
            at: now,
          ),
        );
        final reached = await ctl.finished(
          const ActivityDone(
            kind: ActivityKind.litCheck,
            headline: 'Lamp lit',
            topicId: 't1',
            correct: 5,
            total: 5,
          ),
          firstLampLit: true,
        );
        expect(reached, [Milestone.firstLamp]);
        final m = c.read(engageMemoryProvider).value!;
        expect(m.resume, isNull);
        expect(m.activeDays, ['2026-12-03']);
        expect(m.best, 1.0);
        expect(
          await ctl.finished(
            const ActivityDone(kind: ActivityKind.practice, headline: 'x'),
          ),
          isEmpty,
        );
      },
    );
  });

  group('analytics', () {
    AnalyticsClient client({
      required bool allowed,
      required _Sink sink,
      MemoryKeyValue? kv,
    }) => AnalyticsClient(
      store: kv ?? MemoryKeyValue(),
      sink: sink,
      clock: () => now,
      allowed: () => allowed,
      batchSize: 2,
      maxQueue: 3,
    );

    test('nothing is recorded without consent', () async {
      final sink = _Sink();
      final a = client(allowed: false, sink: sink);
      await a.track(Ev.screen, {'screen': '/today'});
      expect(a.queued, 0);
      await a.flush();
      expect(sink.batches, isEmpty);
    });

    test(
      'keeps only plain properties, caps the queue and sends in batches',
      () async {
        final sink = _Sink();
        final kv = MemoryKeyValue();
        final a = client(allowed: true, sink: sink..accept = false, kv: kv);
        await a.track(Ev.screen, {'screen': '/today', 'email': 'a@b.example'});
        await a.track(Ev.activityDone, {'kind': 'practice'});
        await a.track(Ev.activityDone, {'kind': 'lesson'});
        await a.track(Ev.activityDone, {'kind': 'mock'});
        expect(a.queued, 3);
        final stored =
            jsonDecode((await kv.read(AnalyticsClient.storageKey))!) as List;
        expect(jsonEncode(stored), isNot(contains('a@b.example')));
        sink.accept = true;
        await a.flush();
        expect(a.queued, 0);
        expect(sink.batches.map((b) => b.length), [2, 1]);
      },
    );

    test('a refused batch stays queued for later', () async {
      final sink = _Sink()..accept = false;
      final a = client(allowed: true, sink: sink);
      await a.track(Ev.screen, {'screen': '/map'});
      await a.flush();
      expect(a.queued, 1);
    });
  });

  group('helpers', () {
    test('reminder time and safe routes', () {
      expect(formatReminderTime(19 * 60), '7:00 pm');
      expect(formatReminderTime(7 * 60 + 5), '7:05 am');
      expect(formatReminderTime(0), '12:00 am');
      expect(isSafeRoute('/lesson/t1'), isTrue);
      expect(isSafeRoute('https://x.example'), isFalse);
      expect(isSafeRoute('//x.example'), isFalse);
    });

    test('plan item routes', () {
      expect(routeForPlanItem(item()), '/lesson/t-polity-1');
      expect(
        routeForPlanItem(item(kind: PlanItemKindView.practice)),
        '/practice/tnpsc-group-4?topicId=t-polity-1',
      );
      expect(routeForPlanItem(item(kind: PlanItemKindView.mock)), '/exam-hall');
    });
  });

  group('widgets', () {
    Widget app(Widget child, {double scale = 1}) => ProviderScope(
      child: MaterialApp(
        theme: HmTheme.light(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        ),
      ),
    );

    final next = computeNextActions(
      NextActionInputs(
        now: now,
        today: today(relight: 2),
        examCode: 'tnpsc-group-4',
      ),
    );

    testWidgets(
      'Today hero: one tap starts the step; the quick option is there',
      (tester) async {
        NextAction? opened;
        await tester.pumpWidget(
          app(NextActionHero(next: next, onOpen: (a) => opened = a)),
        );
        expect(find.text('Fundamental rights'), findsOneWidget);
        await tester.tap(find.byKey(const Key('today-next-start')));
        expect(opened!.route, '/lesson/t-polity-1');
        await tester.tap(find.byKey(const Key('today-next-quick')));
        expect(opened!.kind, NextActionKind.quickRecall);
      },
    );

    testWidgets(
      'completion panel: facts, next step, alternatives, done for today',
      (tester) async {
        NextAction? opened;
        var stopped = false;
        await tester.pumpWidget(
          app(
            NextStepView(
              done: const ActivityDone(
                kind: ActivityKind.practice,
                headline: 'Session done',
                facts: [(value: '8 of 10', label: 'right')],
              ),
              next: next,
              onOpen: (a) => opened = a,
              onDoneForToday: () => stopped = true,
            ),
          ),
        );
        expect(find.text('8 of 10'), findsOneWidget);
        expect(find.text('Fundamental rights'), findsOneWidget);
        await tester.tap(find.byKey(const Key('next-step-start')));
        expect(opened!.route, '/lesson/t-polity-1');
        await tester.tap(find.byKey(const Key('next-step-alt-relight')));
        expect(opened!.route, '/relight');
        await tester.ensureVisible(find.byKey(const Key('next-step-stop')));
        await tester.tap(find.byKey(const Key('next-step-stop')));
        expect(stopped, isTrue);
      },
    );

    testWidgets('completion panel at 200% text keeps 48 dp targets', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          NextStepView(
            done: const ActivityDone(
              kind: ActivityKind.focus,
              headline: 'Done',
            ),
            next: next,
            onOpen: (_) {},
            onDoneForToday: () {},
          ),
          scale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      final stop = tester.getSize(find.byKey(const Key('next-step-stop')));
      expect(stop.height, greaterThanOrEqualTo(48));
    });

    testWidgets('notification explainer says what is sent and has Not now', (
      tester,
    ) async {
      await tester.pumpWidget(app(const NotifyExplainerView()));
      expect(find.text('Not now'), findsOneWidget);
      expect(find.textContaining('quiet hours'), findsOneWidget);
      expect(find.byKey(const Key('notify-yes')), findsOneWidget);
    });

    testWidgets('journey shows only real numbers and its collections', (
      tester,
    ) async {
      var opened = '';
      await tester.pumpWidget(
        app(
          SizedBox(
            height: 2000,
            child: JourneyBody(
              data: JourneyData(
                now: now,
                levels: const [
                  LevelProgress('basics', 3, 5),
                  LevelProgress('core', 1, 10),
                ],
                gold: 1,
                level: 2,
                xp: 120,
                trophies: [(title: 'First lamp', at: now)],
                activeDays: const ['2026-12-01', '2026-12-03'],
              ),
              onOpenSaved: () => opened = 'saved',
              onOpenMistakes: () => opened = 'mistakes',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('4 of 15 lamps lit'), findsOneWidget);
      expect(find.text('First lamp'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('journey-mistakes')));
      await tester.tap(find.byKey(const Key('journey-mistakes')));
      expect(opened, 'mistakes');
    });

    test('search suggestions come from the exam syllabus', () {
      const map = StudyMapView(
        examCode: 'g4',
        totalTopics: 3,
        subjects: [
          SubjectView(
            code: 'polity',
            name: 'Indian Polity',
            order: 1,
            topics: [
              TopicView(id: 'a', name: 'Preamble', order: 1, hasLesson: true),
              TopicView(id: 'b', name: 'Rights', order: 2, hasLesson: true),
              TopicView(id: 'c', name: 'Duties', order: 3, hasLesson: true),
            ],
          ),
        ],
      );
      expect(suggestedTopics(map), ['Preamble', 'Rights', 'Indian Polity']);
      expect(suggestedTopics(map, exclude: 'preamble'), [
        'Rights',
        'Indian Polity',
      ]);
    });
  });
}

class _Sink implements AnalyticsSink {
  final batches = <List<AnalyticsEvent>>[];
  bool accept = true;

  @override
  Future<bool> send(List<AnalyticsEvent> batch) async {
    if (!accept) return false;
    batches.add(batch);
    return true;
  }
}

class _FixedRepo implements NextActionRepository {
  @override
  Future<NextActions> next() async => const NextActions(
    primary: NextAction(
      kind: NextActionKind.map,
      title: 'From the phone',
      reason: 'x',
      route: '/map',
    ),
  );
}
