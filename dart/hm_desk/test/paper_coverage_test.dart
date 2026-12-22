// r23: Paper coverage in Desk: per-exam stages with per-source "Run now", placing unplaced papers in bulk, and adding
// an official paper by its address.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  final calls = <String>[];
  bool failAdd = false;
  List<Map<String, dynamic>> unplaced = [_row('a', 'trb-pg'), _row('b', null)];

  @override
  Future<Map<String, dynamic>> deskPaperCoverage() async => {
    'items': [_cov],
    'totals': {'drafted': 300, 'live': 40},
  };

  @override
  Future<Map<String, dynamic>> deskUnplacedPapers({
    String? sourceId,
    int offset = 0,
    int limit = 50,
  }) async => {'items': unplaced, 'total': unplaced.length};

  @override
  Future<Map<String, dynamic>> assignDeskPapers(
    List<String> urls, {
    String? examCode,
  }) async {
    calls.add('assign:${urls.join(',')}:$examCode');
    unplaced = [];
    return {
      'assigned': urls.length,
      'queued': urls.length,
      'skipped': <String>[],
    };
  }

  @override
  Future<Map<String, dynamic>> addDeskPaper(Map<String, Object?> body) async {
    calls.add(
      'add:${body['sourceId']}:${body['url']}:${body['examCode']}:${body['year']}',
    );
    if (failAdd) {
      throw const HmApiException(
        'VALIDATION_FAILED',
        'The address must be https on an official host of upsc.',
        statusCode: 422,
      );
    }
    return {'queued': true, 'via': 'fetch', 'message': 'Queued.'};
  }

  @override
  Future<Map<String, dynamic>> runDeskPaperSource(String id) async {
    calls.add('run:$id');
    return {'queued': true};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Map<String, dynamic> _row(String id, String? suggested) => {
  'url': 'https://www.trb.tn.gov.in/$id.pdf',
  'sourceId': 'trb-tn',
  'title': 'Post Graduate Assistant $id',
  'linkText': '',
  'examCode': 'trb-tn-other',
  'kind': 'answer_key',
  'year': 2024,
  'suggestedExam': suggested,
  'suggestedConfidence': suggested == null ? null : 0.85,
};

final _cov = <String, dynamic>{
  'examCode': 'tnpsc-group-4',
  'found': 20,
  'papersFound': 12,
  'keysFound': 8,
  'downloaded': 18,
  'parsed': 15,
  'drafted': 300,
  'approved': 120,
  'live': 40,
  'sources': [
    {'id': 'tnpsc', 'enabled': true, 'lastCrawlAt': null, 'lastStatus': 'ok'},
    {'id': 'old', 'enabled': false, 'lastCrawlAt': null, 'lastStatus': null},
  ],
};

Future<void> _pump(
  WidgetTester tester,
  Widget w,
  _Api api, {
  double scale = 1,
  Size size = const Size(1200, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [hmApiProvider.overrideWithValue(api)],
      child: MediaQuery(
        data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: HmTheme.dark(),
          home: Scaffold(body: SingleChildScrollView(child: w)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('coverage card shows every stage and runs only enabled sources', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, CoverageCard(row: _cov), api);
    for (final (_, label) in coverageStages) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      tester
          .widget<TextButton>(
            find.byKey(const Key('cov-run-tnpsc-group-4-old')),
          )
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('cov-run-tnpsc-group-4-tnpsc')));
    await tester.pumpAndSettle();
    expect(api.calls, ['run:tnpsc']);
    expect(find.textContaining('Crawl of tnpsc queued'), findsOneWidget);
  });

  testWidgets(
    'unplaced papers: accept suggestions in bulk, or one exam for all',
    (tester) async {
      final api = _Api();
      await _pump(tester, const UnplacedPapersCard(), api);
      expect(find.textContaining('suggested trb-pg'), findsOneWidget);
      expect(find.textContaining('no suggestion'), findsOneWidget);
      final accept = find.byKey(const Key('unplaced-accept'));
      expect(tester.widget<FilledButton>(accept).onPressed, isNull);
      await tester.tap(
        find.byKey(const Key('unplaced-https://www.trb.tn.gov.in/a.pdf')),
      );
      await tester.tap(
        find.byKey(const Key('unplaced-https://www.trb.tn.gov.in/b.pdf')),
      );
      await tester.pump();
      final assign = find.byKey(const Key('unplaced-assign'));
      expect(tester.widget<FilledButton>(assign).onPressed, isNull);
      await tester.enterText(find.byKey(const Key('unplaced-exam')), 'trb-bt');
      await tester.pump();
      await tester.tap(assign);
      await tester.pumpAndSettle();
      expect(api.calls.single, startsWith('assign:'));
      expect(api.calls.single, endsWith(':trb-bt'));
      expect(find.textContaining('Placed 2'), findsOneWidget);
      expect(find.textContaining('Nothing to place'), findsOneWidget);
    },
  );

  testWidgets('add a paper: checks the form, queues it, shows server reasons', (
    tester,
  ) async {
    final api = _Api();
    await _pump(tester, const AddPaperCard(), api);
    final submit = find.byKey(const Key('add-submit'));
    await tester.enterText(
      find.byKey(const Key('add-url')),
      'http://upsc.gov.in/a.pdf',
    );
    await tester.pump();
    expect(find.textContaining('https address'), findsOneWidget);
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    await tester.enterText(
      find.byKey(const Key('add-url')),
      'https://upsc.gov.in/a.pdf',
    );
    await tester.enterText(find.byKey(const Key('add-exam')), 'upsc-cse');
    await tester.enterText(find.byKey(const Key('add-year')), '2024');
    await tester.enterText(
      find.byKey(const Key('add-title')),
      'CSE Prelims GS I',
    );
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(
      api.calls.single,
      'add:upsc:https://upsc.gov.in/a.pdf:upsc-cse:2024',
    );
    expect(find.text('Queued.'), findsOneWidget);

    api.failAdd = true;
    await tester.enterText(
      find.byKey(const Key('add-url')),
      'https://upsc.gov.in/b.pdf',
    );
    await tester.pump();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.textContaining('official host of upsc'), findsOneWidget);
  });

  for (final scale in [1.0, 2.0]) {
    final golden = 'goldens/paper_coverage_card_${(scale * 100).round()}.png';
    // Baselines are recorded with `flutter test --update-goldens` on the Linux CI image; until one is committed the
    // comparison is skipped rather than failing on a missing file.
    testWidgets(
      'golden: coverage card at ${scale * 100}% text',
      skip: !File('test/$golden').existsSync(),
      (tester) async {
        await _pump(
          tester,
          SizedBox(width: 560, child: CoverageCard(row: _cov)),
          _Api(),
          scale: scale,
        );
        await expectLater(find.byType(CoverageCard), matchesGoldenFile(golden));
      },
    );
  }
}
