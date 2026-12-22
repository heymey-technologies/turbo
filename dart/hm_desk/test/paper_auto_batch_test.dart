// r24: the auto-checked batch on Paper questions. One reviewer click approves it, after a confirmation; nothing is
// approved without that click.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_desk/hm_desk.dart';

class _Api implements HmApi {
  _Api({this.auto = 12, this.failed = 0});
  final int auto;
  final int failed;
  final calls = <String>[];
  final states = <String?>[];

  @override
  Future<Map<String, dynamic>> deskPaperQuestions({
    String status = 'pending',
    String? examCode,
    String sort = 'default',
    double? maxConfidence,
    bool duplicatesOnly = false,
    String? cursor,
    String? reviewState,
  }) async {
    states.add(reviewState);
    return <String, dynamic>{
      'items': <Object?>[],
      'nextCursor': null,
      'counts': <String, Object?>{
        'pending': 40,
        'approved': 0,
        'rejected': 0,
        'autoChecked': auto,
      },
    };
  }

  @override
  Future<Map<String, dynamic>> approveAutoCheckedPaperQuestions({
    String? examCode,
    int limit = 100,
  }) async {
    calls.add('approve-auto:$limit');
    return {
      'approved': auto - failed,
      'failed': [
        for (var i = 0; i < failed; i++)
          {'id': 'x$i', 'reason': 'VALIDATION_FAILED'},
      ],
      'remaining': failed,
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Future<void> _pump(WidgetTester tester, _Api api) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: const MaterialApp(home: Scaffold(body: PaperQuestionsScreen())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'approving the auto-checked batch asks first, then reports the result',
    (tester) async {
      final api = _Api();
      await _pump(tester, api);
      expect(
        find.text('12 questions passed every automatic check'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('pq-approve-auto')));
      await tester.pumpAndSettle();
      expect(api.calls, isEmpty); // the dialog comes first
      await tester.tap(find.byKey(const Key('pq-approve-auto-confirm')));
      await tester.pumpAndSettle();
      expect(api.calls, ['approve-auto:100']);
      expect(find.text('Approved 12 questions.'), findsOneWidget);
    },
  );

  testWidgets('cancel approves nothing; failures are reported plainly', (
    tester,
  ) async {
    final api = _Api(auto: 5, failed: 2);
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('pq-approve-auto')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(api.calls, isEmpty);
    await tester.tap(find.byKey(const Key('pq-approve-auto')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pq-approve-auto-confirm')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Approved 3 questions. 2 could not be approved and stay in the list.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'no batch card when nothing is auto-checked; the filter asks for auto-checked only',
    (tester) async {
      final api = _Api(auto: 0);
      await _pump(tester, api);
      expect(find.byKey(const Key('pq-approve-auto')), findsNothing);
      await tester.tap(find.byKey(const Key('pq-auto-only')));
      await tester.pumpAndSettle();
      expect(api.states.last, 'auto_checked');
    },
  );
}
