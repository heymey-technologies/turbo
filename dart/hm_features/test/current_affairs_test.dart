// Current affairs: cards from the API, grouped by day, with a link to the official page. The cards below are test text.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:hm_features/hm_features.dart';
import 'package:material_ui/material_ui.dart';

Map<String, dynamic> _card(
  int n,
  String day, {
  String category = 'economy',
}) => {
  'id': 'c$n',
  'title': 'Test card $n',
  'summary': 'Test summary $n, long enough to wrap over more than one line.',
  'category': category,
  'eventDate': day,
  'sourceName': 'Test office',
  'sourceUrl': 'https://www.test.gov.in/$n',
};

class _Api implements HmApi {
  _Api(this.answer);

  /// Answers one request; throw to fail it.
  FutureOr<Map<String, dynamic>> Function(String? category, String? cursor)
  answer;
  final asked = <(String?, String?)>[];

  @override
  Future<Map<String, dynamic>> listCurrentAffairs({
    String? category,
    String? cursor,
  }) async {
    asked.add((category, cursor));
    return answer(category, cursor);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Links implements LinkOpener {
  final opened = <String>[];

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return true;
  }
}

Map<String, dynamic> _page(List<Map<String, dynamic>> items, [String? next]) =>
    {'items': items, 'nextCursor': next};

Future<_Links> _pump(
  WidgetTester tester,
  _Api api, {
  double scale = 1,
  bool settle = true,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final links = _Links();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        hmApiProvider.overrideWithValue(api),
        linkOpenerProvider.overrideWithValue(links),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? HmTheme.light(),
        home: Builder(
          builder: (c) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: CurrentAffairsScreen(onOpenAlerts: () {}),
          ),
        ),
      ),
    ),
  );
  settle ? await tester.pumpAndSettle() : await tester.pump();
  return links;
}

void main() {
  testWidgets('shows a loading state first', (tester) async {
    final wait = Completer<Map<String, dynamic>>();
    await _pump(tester, _Api((_, _) => wait.future), settle: false);
    expect(find.byType(HmSkeletonList), findsOneWidget);
    wait.complete(_page([]));
    await tester.pumpAndSettle();
  });

  testWidgets('with no cards it says so and offers no topic filter', (
    tester,
  ) async {
    await _pump(tester, _Api((_, _) => _page([])));
    expect(find.text('No cards yet'), findsOneWidget);
    expect(find.text('Open Exam Alerts'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNothing);
  });

  testWidgets('groups cards by day and opens the official page', (
    tester,
  ) async {
    final links = await _pump(
      tester,
      _Api(
        (_, _) => _page([
          _card(1, '2026-12-28'),
          _card(2, '2026-12-28'),
          _card(3, '2026-12-27'),
        ]),
      ),
    );
    expect(find.text('28 December 2026'), findsOneWidget);
    expect(find.text('27 December 2026'), findsOneWidget);
    expect(find.text('Test card 2'), findsOneWidget);
    expect(find.text('Read it at Test office (test.gov.in)'), findsNWidgets(3));
    await tester.tap(find.byKey(const Key('current-affairs-source-c1')));
    await tester.pumpAndSettle();
    expect(links.opened, ['https://www.test.gov.in/1']);
  });

  testWidgets('offline says so, and trying again loads the cards', (
    tester,
  ) async {
    final api = _Api((_, _) => throw HmApiException.network());
    await _pump(tester, api);
    expect(find.text('No connection'), findsOneWidget);
    api.answer = (_, _) => _page([_card(1, '2026-12-28')]);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Test card 1'), findsOneWidget);
  });

  testWidgets('a topic asks the server, and an empty topic keeps the filter', (
    tester,
  ) async {
    final api = _Api(
      (category, _) =>
          _page(category == null ? [_card(1, '2026-12-28')] : const []),
    );
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('current-affairs-states')));
    await tester.pumpAndSettle();
    expect(api.asked.last, ('states', null));
    expect(find.text('No cards in States'), findsOneWidget);
    await tester.tap(find.byKey(const Key('current-affairs-all')));
    await tester.pumpAndSettle();
    expect(find.text('Test card 1'), findsOneWidget);
  });

  testWidgets('older cards are added below; a failure keeps what is shown', (
    tester,
  ) async {
    var fail = true;
    final api = _Api((_, cursor) {
      if (cursor == null) return _page([_card(1, '2026-12-28')], 'next');
      if (fail) throw HmApiException.network();
      return _page([_card(2, '2026-12-27')]);
    });
    await _pump(tester, api);
    await tester.tap(find.byKey(const Key('current-affairs-more')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Test card 1'), findsOneWidget);
    expect(find.textContaining('You are offline'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    fail = false;
    await tester.tap(find.byKey(const Key('current-affairs-more')));
    await tester.pumpAndSettle();
    expect(find.text('Test card 1'), findsOneWidget);
    expect(find.text('Test card 2'), findsOneWidget);
    expect(find.byKey(const Key('current-affairs-more')), findsNothing);
  });

  testWidgets('200% text on a narrow phone does not overflow', (tester) async {
    await _pump(
      tester,
      _Api(
        (_, _) => _page([
          {
            ..._card(1, '2026-12-28', category: 'environment'),
            'sourceName':
                'A test office with a very long name that has to wrap onto more lines',
          },
        ], 'next'),
      ),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Test card 1'), findsOneWidget);
  });

  for (final (t, theme) in [
    ('light', HmTheme.light()),
    ('dark', HmTheme.dark()),
  ]) {
    for (final (tag, scale) in [('', 1.0), ('_200', 2.0)]) {
      testWidgets('cards golden ($t$tag)', (tester) async {
        await _pump(
          tester,
          _Api(
            (_, _) => _page([
              _card(1, '2026-12-28'),
              _card(2, '2026-12-28', category: 'environment'),
              _card(3, '2026-12-27', category: 'states'),
            ], 'next'),
          ),
          theme: theme,
          scale: scale,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/current_affairs_cards_$t$tag.png'),
        );
      });
    }
  }
}
