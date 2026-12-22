@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  int built = 0;

  @override
  Future<Map<String, dynamic>> deskMockCoverage() async => {
    'items': [
      {
        'examCode': 'exam-a',
        'examName': 'Exam A',
        'paperName': 'Practice test (not the official pattern)',
        'sections': [
          {'name': 'Practice questions', 'needed': 25, 'available': 12},
        ],
        'durationMinutes': 30,
        'totalQuestions': 25,
        'difficulty': {'easy': 7, 'medium': 4, 'hard': 1},
        'needsHard': 6,
        'issues': <String>[],
        'liveIssues': <String>[],
        'notes': [
          'This is a practice pattern, not the official exam pattern. Learners see these as practice tests. Add the official pattern in Tracks.',
        ],
        'liveFull': 0,
        'liveFree': 0,
        'liveSectional': 0,
        'archived': 0,
        'practice': true,
        'missing':
            'Needs more reviewed questions: Practice questions 12 of 25.',
      },
      {
        'examCode': 'exam-b',
        'examName': 'Exam B',
        'paperName': 'Preliminary paper',
        'sections': <Map<String, dynamic>>[],
        'durationMinutes': 0,
        'totalQuestions': 100,
        'difficulty': {'easy': 0, 'medium': 0, 'hard': 0},
        'needsHard': 0,
        'issues': [
          'No time limit is set for this paper. Add the official duration in Tracks.',
        ],
        'liveIssues': [
          'auto-exam-b-full-1: Reasoning has 4 questions; the exam asks 5.',
        ],
        'notes': <String>[],
        'liveFull': 1,
        'liveFree': 1,
        'liveSectional': 0,
        'archived': 0,
        'practice': false,
        'missing':
            'Full tests are paused until the pattern problems below are fixed.',
      },
    ],
    'targets': {
      'full': 10,
      'sectional': 5,
      'freeFull': 2,
      'mix': {'easy': 20, 'medium': 50, 'hard': 30},
      'mixValid': true,
    },
  };

  @override
  Future<Map<String, dynamic>> deskBuildMocks({String? examCode}) async {
    built++;
    return {'done': false, 'created': 3, 'archived': 1, 'blocked': 1};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Widget _app(_Api api, ThemeData theme, double scale) => ProviderScope(
  retry: (_, _) => null,
  overrides: [hmApiProvider.overrideWithValue(api)],
  child: MaterialApp(
    theme: theme,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: const Scaffold(body: MocksDeskScreen()),
  ),
);

void main() {
  testWidgets('build mocks now reports what changed', (tester) async {
    tester.view.physicalSize = const Size(1200, 1700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final api = _Api();
    await tester.pumpWidget(_app(api, HmTheme.light(), 1));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mocks-build')));
    await tester.pumpAndSettle();
    expect(api.built, 1);
    expect(
      find.text(
        'Added 3 mocks, retired 1. 1 exams have no full test yet because of pattern problems below. Some exams are left: press again.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Fix: No time limit is set for this paper. Add the official duration in Tracks.',
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'Live test does not match: auto-exam-b-full-1: Reasoning has 4 questions; the exam asks 5.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('hard-exam-a')), findsOneWidget);
    expect(find.textContaining('Needs 6 more hard questions'), findsOneWidget);
    expect(
      find.text(
        'New full tests aim at 20% easy, 50% medium and 30% hard questions. Change it in Settings.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Needs more reviewed questions: Practice questions 12 of 25.'),
      findsOneWidget,
    );
  });

  for (final (name, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (scale, suffix) in const [(1.0, ''), (2.0, '_200')]) {
      testWidgets('desk mocks golden ($name$suffix)', (tester) async {
        tester.view.physicalSize = Size(
          scale > 1 ? 900 : 1200,
          scale > 1 ? 2400 : 1300,
        );
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(_Api(), theme, scale));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MocksDeskScreen),
          matchesGoldenFile('goldens/desk_mocks_$name$suffix.png'),
        );
      });
    }
  }
}
