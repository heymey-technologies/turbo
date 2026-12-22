// D-2026-12-02-02: the Automation log lists what the automation did; staff undo in bulk, and verify or unpublish
// auto-published questions by exam and year.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_desk/hm_desk.dart';

class _Api implements HmApi {
  _Api({this.items = const []});
  final List<Map<String, Object?>> items;
  final calls = <String>[];

  @override
  Future<Map<String, dynamic>> automationLog({
    String? kind,
    bool? undone,
    int limit = 50,
    int offset = 0,
  }) async {
    calls.add('log:$kind');
    return {'items': items, 'total': items.length};
  }

  @override
  Future<Map<String, dynamic>> undoAutomation(List<int> ids) async {
    calls.add('undo:${ids.join(',')}');
    return {'undone': ids.length, 'skipped': 0};
  }

  @override
  Future<Map<String, dynamic>> bulkVerifyPaperQuestions({
    String? examCode,
    int? year,
    String? sourceUrl,
  }) async {
    calls.add('verify:$examCode:$year');
    return {'count': 7};
  }

  @override
  Future<Map<String, dynamic>> bulkUnpublishPaperQuestions({
    String? examCode,
    int? year,
    String? sourceUrl,
  }) async {
    calls.add('unpublish:$examCode:$year');
    return {'count': 2};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Map<String, Object?> _row(int id, String kind, {String? undoneAt}) => {
  'id': id,
  'kind': kind,
  'ref': 'r$id',
  'examCode': 'tnpsc-group-4',
  'summary':
      'Published an auto-checked question from an official tnpsc-group-4 paper.',
  'payload': <String, Object?>{},
  'createdAt': '2026-12-02T21:30:00.000Z',
  'undoneAt': undoneAt,
};

Future<void> _pump(WidgetTester tester, _Api api) async {
  tester.view.physicalSize = const Size(1200, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: const MaterialApp(home: Scaffold(body: AutomationLogScreen())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('selected actions are undone together after a confirmation', (
    tester,
  ) async {
    final api = _Api(
      items: [
        _row(2, 'question_published'),
        _row(1, 'alert_published'),
        _row(3, 'topic_tagged', undoneAt: '2026-12-03T05:00:00.000Z'),
      ],
    );
    await _pump(tester, api);
    expect(find.text('Undone'), findsOneWidget);
    expect(
      find.byKey(const Key('auto-pick-3')),
      findsNothing,
    ); // already undone
    await tester.tap(find.byKey(const Key('auto-pick-2')));
    await tester.tap(find.byKey(const Key('auto-pick-1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('auto-undo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('auto-undo-confirm')));
    await tester.pumpAndSettle();
    expect(api.calls.where((c) => c.startsWith('undo:')), ['undo:2,1']);
    expect(find.text('Undid 2 actions.'), findsOneWidget);
  });

  testWidgets('verify and unpublish by exam and year', (tester) async {
    final api = _Api();
    await _pump(tester, api);
    expect(
      find.text('Nothing has been done automatically yet.'),
      findsOneWidget,
    );
    await tester.enterText(find.byKey(const Key('auto-exam')), 'tnpsc-group-4');
    await tester.enterText(find.byKey(const Key('auto-year')), '2024');
    await tester.tap(find.byKey(const Key('auto-verify')));
    await tester.pumpAndSettle();
    expect(find.text('Marked 7 questions as checked.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('auto-unpublish')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('auto-unpublish-confirm')));
    await tester.pumpAndSettle();
    expect(api.calls, contains('verify:tnpsc-group-4:2024'));
    expect(api.calls, contains('unpublish:tnpsc-group-4:2024'));
    expect(find.text('Took 2 questions off learners.'), findsOneWidget);
  });
}
