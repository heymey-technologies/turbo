// R30: Ops Content coverage. Largest gap first, bulk publishing asks first (dry run, then a confirmation with a checkbox),
// runs in chunks, and offers Undo through the Automation log. Lessons and questions are ADMIN only.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_desk/hm_desk.dart';

class _Api implements HmApi {
  final calls = <String>[];
  final undone = <List<int>>[];
  int _waiting = 3;

  @override
  Future<Map<String, dynamic>> deskContentCoverage() async => {
    'items': [
      {
        'examCode': 'ctet',
        'name': 'CTET',
        'topics': 10,
        'topicsHeld': 3,
        'topicsWithLessons': 5,
        'lessonsInReview': 4,
        'topicsWithQuestions': 0,
        'questionsInReview': 7,
        'questionsPublished': 0,
        'papersPending': 12,
        'papersAutoChecked': 9,
        'papersApproved': 0,
        'pyqPublished': 0,
        'gapPercent': 75,
      },
    ],
    'generatedAt': '2026-12-04T10:00:00Z',
  };

  @override
  Future<Map<String, dynamic>> deskContentPublish({
    required String kind,
    required String examCode,
    bool dryRun = false,
    bool confirmReviewed = false,
    int limit = 200,
  }) async {
    calls.add('$kind:$examCode:${dryRun ? 'dry' : 'run'}:$confirmReviewed');
    if (dryRun) {
      return {
        'matched': _waiting,
        'changed': 0,
        'remaining': _waiting,
        'logId': null,
        'note': 'Official-syllabus topics appear on the Study Map.',
      };
    }
    final step = _waiting > 2 ? 2 : _waiting;
    _waiting -= step;
    return {
      'matched': _waiting + step,
      'changed': step,
      'remaining': _waiting,
      'logId': 40 + calls.length,
      'note': '',
    };
  }

  @override
  Future<Map<String, dynamic>> undoAutomation(List<int> ids) async {
    undone.add(ids);
    return {'undone': ids.length, 'skipped': 0};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, _Api api, {required bool admin}) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MaterialApp(
        home: Scaffold(body: ContentCoverageScreen(isAdmin: admin)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows the gap and, for OPS, only the topics button', (
    tester,
  ) async {
    await _pump(tester, _Api(), admin: false);
    expect(find.text('CTET'), findsOneWidget);
    expect(find.textContaining('Gap 75%'), findsOneWidget);
    expect(find.byKey(const Key('content-topics-ctet')), findsOneWidget);
    expect(find.byKey(const Key('content-lessons-ctet')), findsNothing);
    expect(find.byKey(const Key('content-questions-ctet')), findsNothing);
  });

  testWidgets('an admin also sees lessons and questions', (tester) async {
    await _pump(tester, _Api(), admin: true);
    expect(find.byKey(const Key('content-lessons-ctet')), findsOneWidget);
    expect(find.byKey(const Key('content-questions-ctet')), findsOneWidget);
  });

  testWidgets(
    'publishing counts first, needs the checkbox, runs in chunks and can be undone',
    (tester) async {
      final api = _Api();
      await _pump(tester, api, admin: false);
      await tester.tap(find.byKey(const Key('content-topics-ctet')));
      await tester.pumpAndSettle();
      expect(api.calls, [
        'topics:ctet:dry:false',
      ]); // nothing changes before the dialog is confirmed
      final publish = find.byKey(const Key('content-confirm-publish'));
      expect(tester.widget<FilledButton>(publish).onPressed, isNull);
      await tester.tap(find.byKey(const Key('content-confirm-checked')));
      await tester.pumpAndSettle();
      await tester.tap(publish);
      await tester.pumpAndSettle();
      expect(api.calls.skip(1), [
        'topics:ctet:run:true',
        'topics:ctet:run:true',
      ]); // 3 waiting, 2 per chunk
      expect(find.text('Published 3 for CTET.'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(api.undone, [
        [42, 43],
      ]);
    },
  );
}
