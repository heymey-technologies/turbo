// r21 personalisation: the papers screen opens on the learner's main exam, never on a fixed TNPSC exam.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';

import 'support/fakes.dart';

class _FakeApi implements HmApi {
  final asked = <String?>[];

  @override
  Future<List<Map<String, dynamic>>> listPapers({
    String? examCode,
    int? year,
  }) async {
    asked.add(examCode);
    return [];
  }

  List<Map<String, dynamic>> paperQuestions = [];

  @override
  Future<Map<String, dynamic>> listPaperQuestions(
    String examCode, {
    int? year,
    String? kind,
    int? limit,
  }) async => {'items': paperQuestions};

  @override
  Future<List<Map<String, dynamic>>> listExams() async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets('an SSC CGL learner sees SSC CGL papers first', (tester) async {
    final api = _FakeApi();
    final study = FakeStudyRepository()..main = 'ssc-cgl';
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          hmApiProvider.overrideWithValue(api),
          studyRepositoryProvider.overrideWithValue(study),
        ],
        child: MaterialApp(theme: HmTheme.light(), home: const PapersScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(api.asked, contains('ssc-cgl'));
    expect(api.asked, isNot(contains('tnpsc-group-4')));
    expect(find.textContaining('TNPSC'), findsNothing);
  });

  Future<void> open(WidgetTester tester, _FakeApi api) async {
    // A tall screen so the whole list is built.
    tester.view.physicalSize = const Size(800, 4000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          hmApiProvider.overrideWithValue(api),
          studyRepositoryProvider.overrideWithValue(
            FakeStudyRepository()..main = 'ssc-cgl',
          ),
        ],
        child: MaterialApp(theme: HmTheme.light(), home: const PapersScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'no approved questions: an honest empty state, nothing invented',
    (tester) async {
      await open(tester, _FakeApi());
      expect(find.text('No checked questions yet'), findsOneWidget);
    },
  );

  testWidgets('approved questions from a paper show with the official key', (
    tester,
  ) async {
    final api = _FakeApi()
      ..paperQuestions = [
        {
          'id': 'p1',
          'year': 2023,
          'questionNo': 4,
          'stem': 'Capital of Tamil Nadu?',
          'options': [
            {'id': 'A', 'text': 'Chennai'},
            {'id': 'B', 'text': 'Madurai'},
          ],
          'correctOptionId': 'A',
        },
      ];
    await open(tester, api);
    expect(find.textContaining('Capital of Tamil Nadu?'), findsOneWidget);
    await tester.tap(find.textContaining('Capital of Tamil Nadu?'));
    await tester.pumpAndSettle();
    expect(find.text('Answer: A (from the official key)'), findsOneWidget);
  });
}
