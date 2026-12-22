// r22 follow-up: Desk shows what the papers pipeline knows about each draft, five-option questions, and the Sources screen.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_desk/hm_desk.dart';
import 'package:material_ui/material_ui.dart';

class _Api implements HmApi {
  final calls = <String>[];
  final queries = <String>[];
  var enabled = true;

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
    queries.add('$sort|$maxConfidence|$duplicatesOnly|$cursor');
    return {
      'items': [_q],
      'nextCursor': cursor == null ? '30' : null,
      'counts': {'pending': 31},
    };
  }

  @override
  Future<Map<String, dynamic>> confirmDeskPaperTopic(
    String id,
    String? topicId,
  ) async {
    calls.add('topic:$topicId');
    return {};
  }

  @override
  Future<Map<String, dynamic>> deskPaperSources() async => {
    'items': [_source(enabled: enabled)],
  };

  @override
  Future<Map<String, dynamic>> setDeskPaperSourceEnabled(
    String id,
    bool e,
  ) async {
    calls.add('enable:$id:$e');
    enabled = e;
    return {};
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

Map<String, dynamic> _source({bool enabled = true}) => {
  'id': 'ibps',
  'body': 'IBPS',
  'hosts': ['ibps.in', 'www.ibps.in'],
  'enabled': enabled,
  'crawlEveryHours': 24,
  'lastCrawlAt': '2026-12-01T04:00:00Z',
  'nextCrawlAt': '2026-12-02T04:00:00Z',
  'lastStatus': 'partial',
  'lastError': null,
  'robotsStatus': {'www.ibps.in': 'no_robots_file'},
  'candidates': 14,
  'files': 9,
  'drafts': 420,
};

final _q = <String, dynamic>{
  'id': '0199f5a0-0001-7000-8000-000000000001',
  'status': 'pending',
  'sourceTitle': 'IBPS PO prelims',
  'year': 2024,
  'questionNo': 7,
  'stem': 'Pick the odd one out from the five words given below.',
  'options': [
    for (final l in ['A', 'B', 'C', 'D', 'E']) {'id': l, 'text': 'Word $l'},
  ],
  'correctOptionId': 'E',
  'answerKeySource': 'https://www.ibps.in/key.pdf',
  'sourceUrl': 'https://www.ibps.in/paper.pdf',
  'imageUrls': <String>[],
  'review': {
    'confidence': 0.42,
    'needsReview': true,
    'ocr': true,
    'flags': ['low_ocr'],
    'duplicate': {'ofId': 'x', 'score': 0.97},
    'topic': {
      'id': 't1',
      'name': 'Reasoning',
      'confidence': 0.8,
      'method': 'keyword',
      'confirmed': false,
    },
    'other': {
      'script': 'ta',
      'stem': 'தமிழ் வினா',
      'options': {'A': 'ஒன்று'},
    },
    'paper': {
      'id': 'f1',
      'status': 'parsed',
      'hasTextLayer': false,
      'parseConfidence': 0.5,
      'questionCount': 10,
      'expectedCount': 100,
      'flags': <String>[],
      'stages': {'crawl': 'done', 'ocr': 'done', 'parse': 'done'},
    },
  },
};

Future<void> _pump(
  WidgetTester tester,
  Widget w,
  _Api api, {
  double scale = 1,
  bool scroll = true,
}) async {
  const size = Size(1200, 2400);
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
          home: Scaffold(body: scroll ? SingleChildScrollView(child: w) : w),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('confidence bands use words, not colour alone', () {
    expect(confidenceBand(0.42).$1, contains('check closely'));
    expect(confidenceBand(0.7).$1, contains('quick check'));
    expect(confidenceBand(0.93).$1, 'Confidence 93%');
  });

  testWidgets(
    'a five-option draft shows option E and its review facts; accepting the topic sends it',
    (tester) async {
      final api = _Api();
      await _pump(tester, PaperQuestionCard(question: _q), api);
      expect(find.byKey(const Key('pq-opt-E')), findsOneWidget);
      expect(find.byKey(const Key('pq-confidence')), findsOneWidget);
      expect(find.textContaining('Possible duplicate'), findsOneWidget);
      expect(find.textContaining('Suggested topic: Reasoning'), findsOneWidget);
      expect(find.byKey(const Key('pq-stages')), findsOneWidget);
      expect(find.byKey(const Key('pq-other-text')), findsNothing);
      await tester.tap(find.byKey(const Key('pq-other-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('தமிழ் வினா'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pq-topic-accept')));
      await tester.pumpAndSettle();
      expect(api.calls, ['topic:t1']);
    },
  );

  testWidgets('sorting, filtering and paging ask the server', (tester) async {
    final api = _Api();
    await _pump(tester, const PaperQuestionsScreen(), api, scroll: false);
    expect(api.queries.last, 'default|null|false|null');
    await tester.tap(find.byKey(const Key('pq-low-only')));
    await tester.pumpAndSettle();
    expect(api.queries.last, 'confidence_asc|0.6|false|null');
    await tester.tap(find.byKey(const Key('pq-dup-only')));
    await tester.pumpAndSettle();
    expect(api.queries.last, 'confidence_asc|0.6|true|null');
    await tester.ensureVisible(find.byKey(const Key('pq-next')));
    await tester.tap(find.byKey(const Key('pq-next')));
    await tester.pumpAndSettle();
    expect(api.queries.last, 'confidence_asc|0.6|true|30');
    expect(find.text('Page 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('pq-prev')));
    await tester.pumpAndSettle();
    expect(find.text('Page 1'), findsOneWidget);
  });

  testWidgets(
    'sources: run now and switch off call the API; run is blocked while off',
    (tester) async {
      final api = _Api();
      await _pump(tester, const PaperSourcesScreen(), api, scroll: false);
      expect(find.textContaining('Partly crawled'), findsOneWidget);
      expect(find.textContaining('no robots file'), findsOneWidget);
      expect(
        find.textContaining('14 links found · 9 files · 420 draft questions'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('src-run-ibps')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Crawl queued'), findsOneWidget);
      await tester.tap(find.byKey(const Key('src-switch-ibps')));
      await tester.pumpAndSettle();
      expect(api.calls, ['run:ibps', 'enable:ibps:false']);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('src-run-ibps')))
            .onPressed,
        isNull,
      );
    },
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('golden: review card at ${scale * 100}% text', (tester) async {
      await _pump(
        tester,
        PaperQuestionCard(question: _q),
        _Api(),
        scale: scale,
      );
      await expectLater(
        find.byType(PaperQuestionCard),
        matchesGoldenFile(
          'goldens/paper_review_card_${(scale * 100).round()}.png',
        ),
      );
    });
    testWidgets('golden: source card at ${scale * 100}% text', (tester) async {
      await _pump(
        tester,
        PaperSourceCard(source: _source()),
        _Api(),
        scale: scale,
      );
      await expectLater(
        find.byType(PaperSourceCard),
        matchesGoldenFile(
          'goldens/paper_source_card_${(scale * 100).round()}.png',
        ),
      );
    });
  }
}
