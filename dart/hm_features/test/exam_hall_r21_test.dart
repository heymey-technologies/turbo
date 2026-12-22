// Release 2.1 (CLAUDE.md 10a item 4): the "Something went wrong" root cause, pictures, Free vs Pro and error paths.
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_api/api.dart' as api;
import 'package:hm_features/hm_features.dart';
import 'package:hm_features/src/common/question_image.dart';
import 'package:material_ui/material_ui.dart';

import 'support/exam_hall_fakes.dart';

/// A real reply from the live API (one question kept), with pictures added. `source.pyq` is null, as for every
/// original question: before the fix the generated parser threw on it and the app said "Something went wrong".
final _attemptJson = <String, dynamic>{
  'attemptId': '01a22fe8-b532-734e-9e7a-0de89c424483',
  'mock': {
    'id': '01a21bd8-8d4a-70bf-a030-8ca11cc2983d',
    'code': 'seed-tnpsc-group-4-full-1',
    'examCode': 'tnpsc-group-4',
    'paperCode': 'paper-1',
    'title': 'Practice mock 1',
    'kind': 'full',
    'questionCount': 1,
    'durationMinutes': 1,
    'negativeMarking': false,
    'opensAt': null,
    'lateJoinUntil': null,
    'closesAt': null,
    'free': false,
    'locked': false,
    'myLastAttemptId': '01a22fe8-b532-734e-9e7a-0de89c424483',
  },
  'mode': 'omr',
  'status': 'in_progress',
  'startedAt': '2026-12-01T04:41:49.613Z',
  'deadlineAt': '2026-12-01T04:42:49.613Z',
  'serverNow': '2026-12-01T04:41:49.634Z',
  'sections': [
    {
      'code': 'general',
      'name': 'All questions',
      'questionIds': ['7651ae67-2c98-5aa3-91d8-ef18aac56446'],
      'minutes': null,
    },
  ],
  'questions': [
    {
      'id': '7651ae67-2c98-5aa3-91d8-ef18aac56446',
      'version': 1,
      'topicId': '0199f5a0-0101-7000-8000-000000000101',
      'kind': 'single_choice',
      'language': 'en',
      'stem': 'Which shape is shown?',
      'imageUrl': 'https://cdn.heymey.app/q/shape.png',
      'imageAlt': 'A right-angled triangle',
      'options': [
        {'id': 'A', 'text': 'Triangle'},
        {
          'id': 'B',
          'text': '',
          'imageUrl': 'https://cdn.heymey.app/q/square.png',
          'imageAlt': 'A square',
        },
      ],
      'difficulty': 3,
      'source': {
        'citation': 'HeyMey original question',
        'url': null,
        'pyq': null,
      },
      'affectedNote': null,
    },
  ],
  'answers': <Object>[],
  'ranked': false,
};

void main() {
  group('API replies (root cause of "Something went wrong")', () {
    test(
      'an attempt whose questions have no PYQ facts parses, with pictures',
      () {
        final s = sessionFromApi(api.MockAttemptState.fromJson(_attemptJson)!);
        expect(s.questions.single.imageAlt, 'A right-angled triangle');
        expect(
          s.questions.single.options[1].imageUrl,
          'https://cdn.heymey.app/q/square.png',
        );
        expect(optionLabel(s.questions.single.options[1]), 'Picture: A square');
        expect(optionLabel(s.questions.single.options[0]), 'Triangle');
      },
    );

    test('no State Mock Sunday scheduled is "none", not an error', () {
      final info = api.StateMockInfo.fromJson({
        'mock': null,
        'nextSunday': '2026-12-06',
        'rankPublishAt': null,
      })!;
      expect(stateMockFromApi(info), isNull);
    });

    test(
      'the monthly allowance and the Pro analysis map from the contract',
      () {
        final list = mockListFromApi(
          api.MockList.fromJson({
            'items': <Object>[],
            'allowance': {
              'periodStart': '2026-12-01',
              'resetsAt': '2026-12-31T18:30:00.000Z',
              'freeFullMocksUsed': 1,
              'freeFullMocksLimit': 1,
              'pro': false,
            },
          })!,
        );
        expect(
          list.allowanceLine,
          startsWith('Free full mocks this month: 1 of 1 used for this exam.'),
        );

        final report = reportFromApi(
          api.MockReport.fromJson({
            'attemptId': 'a-1',
            'mockId': 'm-1',
            'examCode': 'ssc-cgl',
            'submittedAt': '2026-12-01T05:00:00.000Z',
            'score': {'numerator': 3, 'denominator': 2},
            'maxScore': {'numerator': 8, 'denominator': 1},
            'scoreDisplay': '1.50',
            'markingSchemeVersion': 2,
            'correct': 1,
            'wrong': 1,
            'unanswered': 2,
            'sections': <Object>[],
            'mistakes': <Object>[],
            'weakTopicIds': <Object>[],
            'ranked': false,
            'fullReportLocked': false,
            'analysis': {
              'timePerQuestion': [
                {'questionId': 'q1', 'seconds': 40, 'outcome': 'correct'},
                {'questionId': 'q2', 'seconds': 90, 'outcome': 'wrong'},
                {'questionId': 'q3', 'seconds': 0, 'outcome': 'unanswered'},
              ],
              'accuracyTrend': [
                {
                  'attemptId': 'a-0',
                  'submittedAt': '2026-11-30T05:00:00.000Z',
                  'accuracyPercent': 40,
                },
                {
                  'attemptId': 'a-1',
                  'submittedAt': '2026-12-01T05:00:00.000Z',
                  'accuracyPercent': 50,
                },
              ],
            },
          })!,
        );
        final a = report.analysis!;
        expect(a.averageAnsweredSeconds, 65);
        expect(a.slowest().map((t) => t.number), [2, 1]);
        expect(a.accuracyTrend.map((p) => p.percent), [40, 50]);
      },
    );
  });

  group('controller', () {
    test('seconds on the open question are sent with the next save', () async {
      final f = ExamHallFakes();
      final h = f.harness();
      final c = h.container.read(examHallControllerProvider.notifier);
      await c.start(mockFull);
      await c.tick();
      await c.tick();
      await c.choose('q1', 'o2');
      expect(f.repo.lastTimeSpent['q1'], 2);
    });

    test(
      'an unexpected failure on start gives a reason and frees the button',
      () async {
        final f = ExamHallFakes()..repo.startThrows = StateError('disk full');
        final h = f.harness();
        final ok = await h.container
            .read(examHallControllerProvider.notifier)
            .start(mockFull);
        final state = h.container.read(examHallControllerProvider);
        expect(ok, isFalse);
        expect(state.phase, ExamPhase.idle);
        expect(state.message, ExamHallCopy.unexpected);
      },
    );
  });

  testWidgets(
    'a picture that cannot load shows what it shows, and can be retried',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: QuestionImage(
              url: 'https://cdn.heymey.app/q/missing.png',
              alt: 'A bar chart of rainfall by month',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('A bar chart of rainfall by month'), findsOneWidget);
      expect(find.text('Load picture again'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(QuestionImage)).label,
        contains('A bar chart of rainfall by month'),
      );
    },
  );
}
