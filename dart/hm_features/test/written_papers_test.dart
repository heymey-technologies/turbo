// r24: read-only written papers (UPSC Mains, CA, CS), server rewards toast and the analytics consent switch.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _q(
  int no,
  String title,
  String stem, {
  int year = 2024,
  num? marks,
  List<Map<String, Object?>> parts = const [],
  String kind = 'descriptive',
}) => {
  'id': '00000000-0000-0000-0000-${no.toString().padLeft(12, '0')}',
  'examCode': 'upsc-cse',
  'year': year,
  'questionNo': no,
  'stem': stem,
  'options': const <Object>[],
  'correctOptionId': null,
  'imageUrls': const <String>[],
  'sourceUrl': 'https://upsc.gov.in/examinations/previous-question-papers',
  'sourceTitle': title,
  'kind': kind,
  'marks': marks,
  'parts': parts,
  'suggestedAnswer': 'MUST NOT SHOW',
  'suggestedAnswerSource': null,
};

final _rows = [
  _q(
    2,
    'General Studies Paper II',
    'Discuss the role of the Finance Commission. (Answer in 250 words)',
    marks: 15,
  ),
  _q(
    1,
    'General Studies Paper II',
    'Explain the doctrine of basic structure. (Answer in 150 words)',
    marks: 10,
  ),
  _q(1, 'Essay', 'Write an essay on one of the following topics.', marks: 125),
  _q(
    1,
    'General Studies Paper I',
    'Answer the following.',
    year: 2023,
    parts: [
      {
        'label': '(a)',
        'text': 'Trace the growth of temple architecture.',
        'marks': 10,
      },
      {'label': '(b)', 'text': 'Comment on monsoon variability.', 'marks': 15},
    ],
  ),
  _q(9, 'Prelims', 'An objective one', kind: 'single_choice'),
];

class _Api implements HmApi {
  _Api({this.fail});
  final Object? fail;

  @override
  Future<Map<String, dynamic>> listPaperQuestions(
    String examCode, {
    int? year,
    String? kind,
    int? limit,
  }) async {
    if (fail != null) throw fail!;
    return {'items': _rows};
  }

  @override
  Future<List<Map<String, dynamic>>> listPapers({
    String? examCode,
    int? year,
  }) async => [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  group('adapter', () {
    test('reads printed word limits', () {
      expect(wordLimitOf('Answer in 150 words.'), 150);
      expect(wordLimitOf('(in about 250 words)'), 250);
      expect(wordLimitOf('not exceeding 200 words'), 200);
      expect(wordLimitOf('Explain briefly.'), isNull);
    });

    test(
      'groups by year and sub-paper, Essay then GS in order, skips objective',
      () {
        final papers = groupDescriptivePapers('upsc-cse', _rows, const []);
        expect(
          [for (final p in papers) '${p.year} ${p.title}'],
          [
            '2024 Essay',
            '2024 General Studies Paper II',
            '2023 General Studies Paper I',
          ],
        );
        final gs2 = papers[1];
        expect([for (final q in gs2.questions) q.number], [1, 2]);
        expect(gs2.totalMarks, 25);
        expect(gs2.questions.first.wordLimit, 150);
        expect(papers[2].questions.single.totalMarks, 25);
      },
    );
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    HmApi? api,
    ThemeData? theme,
    double scale = 1,
  }) async {
    tester.view.physicalSize = scale > 1
        ? const Size(360, 2400)
        : const Size(412, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [hmApiProvider.overrideWithValue(api ?? _Api())],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme ?? HmTheme.light(),
          home: Builder(
            builder: (c) => MediaQuery(
              data: MediaQuery.of(
                c,
              ).copyWith(textScaler: TextScaler.linear(scale)),
              child: home,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('list shows sub-papers and opens a paper without answers', (
    tester,
  ) async {
    await pump(tester, const DescriptivePapersScreen(examCode: 'upsc-cse'));
    expect(find.text('Essay'), findsOneWidget);
    expect(find.text('General Studies Paper II'), findsOneWidget);
    expect(find.text('Prelims'), findsNothing);
    await tester.tap(find.text('General Studies Paper II'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('descriptive-paper-view')), findsOneWidget);
    expect(find.text('150 words'), findsOneWidget);
    expect(find.textContaining('MUST NOT SHOW'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('offline shows the reason and a retry', (tester) async {
    await pump(
      tester,
      const DescriptivePapersScreen(examCode: 'upsc-cse'),
      api: _Api(fail: HmApiException.network()),
    );
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  test('server reward toast text', () {
    expect(
      serverRewardMessage({'earned': <Object>[], 'surprisePoints': null}),
      isNull,
    );
    expect(
      serverRewardMessage({
        'earned': [
          {'code': 'first_lesson', 'points': 20},
        ],
        'surprisePoints': null,
      }),
      'Milestone reached: 20 Points added.',
    );
    expect(
      serverRewardMessage({'earned': <Object>[], 'surprisePoints': 15}),
      'Surprise bonus: 15 Points for studying today.',
    );
  });

  final paper = groupDescriptivePapers('upsc-cse', _rows, const [])[1];
  for (final (name, data) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final scale in [1.0, 2.0]) {
      final tag = scale > 1 ? '_200' : '';
      testWidgets('written paper golden ($name$tag)', (tester) async {
        await pump(
          tester,
          DescriptivePaperScreen(paper: paper),
          theme: data,
          scale: scale,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/written_paper_$name$tag.png'),
        );
      });
    }
  }
}
