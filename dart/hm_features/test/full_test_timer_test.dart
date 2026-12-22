import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_data/hm_data.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

import 'support/exam_hall_fakes.dart';
import 'support/fakes.dart';

class _Clock extends Harness {
  _Clock(List<Override> extra) : super(extra: extra);
  DateTime t = fixedNow;
  @override
  DateTime get now => t;
}

/// Full tests: a visible, server-timed countdown that survives a restart, warns calmly, and submits itself at zero.
void main() {
  group('warnings', () {
    const long = Duration(minutes: 60);
    test(
      'quiet until the last ten minutes, then once more in the last minute',
      () {
        expect(
          timeWarning(const Duration(minutes: 11), total: long),
          TimeWarning.none,
        );
        expect(
          timeWarning(const Duration(minutes: 10), total: long),
          TimeWarning.tenMinutes,
        );
        expect(
          timeWarning(const Duration(minutes: 2), total: long),
          TimeWarning.tenMinutes,
        );
        expect(
          timeWarning(const Duration(minutes: 1), total: long),
          TimeWarning.oneMinute,
        );
        expect(
          timeWarning(const Duration(seconds: 1), total: long),
          TimeWarning.oneMinute,
        );
        expect(timeWarning(Duration.zero, total: long), TimeWarning.none);
      },
    );

    test(
      'a short test skips a warning that would show from the first second',
      () {
        expect(
          timeWarning(
            const Duration(minutes: 9),
            total: const Duration(minutes: 15),
          ),
          TimeWarning.none,
        );
        expect(
          timeWarning(
            const Duration(minutes: 1),
            total: const Duration(minutes: 15),
          ),
          TimeWarning.oneMinute,
        );
        expect(
          timeWarning(
            const Duration(seconds: 30),
            total: const Duration(minutes: 2),
          ),
          TimeWarning.none,
        );
      },
    );

    test('the words are plain', () {
      expect(timeWarningText(TimeWarning.none), isNull);
      expect(
        timeWarningText(TimeWarning.tenMinutes),
        'Less than 10 minutes left. The test submits itself at zero.',
      );
      expect(
        timeWarningText(TimeWarning.oneMinute),
        startsWith('Less than 1 minute left.'),
      );
    });
  });

  group('kind labels', () {
    test('a full test and a sectional test never share a name', () {
      expect(mockFull.kindLabel, 'Full test');
      expect(
        const MockItem(
          id: 's',
          title: 'S',
          examCode: 'x',
          paperCode: 'p',
          kind: MockKindView.sectional,
          questionCount: 25,
          durationMinutes: 20,
          negativeMarking: true,
          free: true,
          locked: false,
        ).kindLabel,
        'Sectional test',
      );
    });
  });

  group('the clock', () {
    test(
      'time left comes from the server deadline and falls as the phone clock moves',
      () async {
        final f = ExamHallFakes();
        final h = _Clock(f.overrides);
        final c = h.container.read(examHallControllerProvider.notifier);
        await c.start(mockFull);
        expect(c.timeLeftNow, const Duration(minutes: 89, seconds: 55));
        h.t = fixedNow.add(const Duration(minutes: 30));
        expect(c.timeLeftNow, const Duration(minutes: 59, seconds: 55));
      },
    );

    test(
      'at zero the test submits itself, once, and the report opens',
      () async {
        final f = ExamHallFakes();
        final h = _Clock(f.overrides);
        final c = h.container.read(examHallControllerProvider.notifier);
        await c.start(mockFull);
        h.t = fixedNow.add(const Duration(minutes: 91));
        await c.tick();
        await c.tick();
        final s = h.container.read(examHallControllerProvider);
        expect(s.message, ExamHallCopy.timeUp);
        expect(s.phase, ExamPhase.finished);
        expect(f.repo.calls.where((x) => x.startsWith('submit')), hasLength(1));
      },
    );

    test('no pause: answers are refused once time is up', () async {
      final f = ExamHallFakes();
      final h = _Clock(f.overrides);
      final c = h.container.read(examHallControllerProvider.notifier);
      await c.start(mockFull);
      h.t = fixedNow.add(const Duration(minutes: 91));
      f.repo.submitError =
          HmApiException.network(); // stays open so we can try to answer
      await c.tick();
      await c.choose('q1', 'o2');
      expect(
        h.container
            .read(examHallControllerProvider)
            .session!
            .answerOf('q1')
            .answered,
        isFalse,
      );
    });

    test(
      'after the app is killed and reopened, the clock is the server deadline, not a fresh start',
      () async {
        final store = MemoryMockAnswerStore();
        await store.setActiveAttempt('a-1');
        final f = ExamHallFakes(store: store)
          ..repo.session = sampleSession(phoneNow: const Duration(minutes: 40));
        final h = _Clock(f.overrides);
        // The phone was off for 40 minutes: only the server deadline counts.
        h.t = fixedNow.add(const Duration(minutes: 40));
        final c = h.container.read(examHallControllerProvider.notifier);
        await c.checkResume();
        expect(await c.resume(), isTrue);
        expect(c.timeLeftNow, const Duration(minutes: 49, seconds: 55));
      },
    );
  });

  group('screens', () {
    testWidgets(
      'the attempt shows a labelled countdown and, in the last ten minutes, one calm warning',
      (tester) async {
        tester.view.physicalSize = const Size(412, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final f = ExamHallFakes();
        f.repo.session = sampleSession(
          startedAt: fixedNow.subtract(const Duration(minutes: 90)),
        );
        final h = _Clock(f.overrides);
        await tester.pumpWidget(h.app(const MockStartScreen(mock: mockFull)));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('mock-start')));
        await tester.pumpAndSettle();
        expect(find.text('Time left'), findsOneWidget);
        expect(find.byKey(const Key('attempt-clock')), findsOneWidget);
        expect(find.byKey(const Key('attempt-time-warning')), findsNothing);
        h.t = fixedNow.add(const Duration(minutes: 85));
        await tester.pump(const Duration(seconds: 1));
        expect(find.byKey(const Key('attempt-time-warning')), findsOneWidget);
        expect(find.text(ExamHallCopy.tenMinutesLeft), findsOneWidget);
      },
    );

    testWidgets(
      'the start screen shows kind, questions, time, negative marking and each section before the clock starts',
      (tester) async {
        tester.view.physicalSize = const Size(412, 1800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final f = ExamHallFakes();
        f.repo.briefView = const MockBriefView(
          sections: [
            BriefSection(
              code: 'e',
              name: 'English language',
              questionCount: 30,
              minutes: 20,
            ),
            BriefSection(
              code: 'q',
              name: 'Quantitative aptitude',
              questionCount: 35,
              minutes: 20,
            ),
          ],
        );
        final h = f.harness();
        await tester.pumpWidget(h.app(const MockStartScreen(mock: mockPro)));
        await tester.pumpAndSettle();
        expect(find.text('Full test · Pro'), findsOneWidget);
        expect(find.byKey(const Key('mock-pattern')), findsOneWidget);
        expect(find.text('180 minutes, one clock'), findsOneWidget);
        expect(find.text('English language'), findsOneWidget);
        expect(find.text('30 questions · 20 minutes'), findsOneWidget);
        expect(find.textContaining(ExamHallCopy.noPause), findsOneWidget);
        expect(find.textContaining('own time'), findsOneWidget);
      },
    );

    testWidgets(
      'the list keeps full tests and sectional tests under their own headings',
      (tester) async {
        tester.view.physicalSize = const Size(412, 2000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        const sectional = MockItem(
          id: 'm-3',
          title: 'Group 4: Aptitude test 1',
          examCode: 'tnpsc-group-4',
          paperCode: 'p',
          kind: MockKindView.sectional,
          questionCount: 25,
          durationMinutes: 45,
          negativeMarking: false,
          free: true,
          locked: false,
        );
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MockListBody(
                list: const MockListView(
                  items: [sectional, mockFull],
                  freeFullMocksUsed: 0,
                  freeFullMocksLimit: 1,
                ),
                now: fixedNow,
                onOpenMock: (_) {},
              ),
            ),
          ),
        );
        expect(find.text('Full tests'), findsOneWidget);
        expect(find.text('Sectional tests'), findsOneWidget);
        expect(
          tester.getTopLeft(find.text('Full tests')).dy,
          lessThan(tester.getTopLeft(find.text('Sectional tests')).dy),
        );
        expect(
          find.textContaining('Sectional test · 25 questions · 45 minutes'),
          findsOneWidget,
        );
      },
    );
  });
}
